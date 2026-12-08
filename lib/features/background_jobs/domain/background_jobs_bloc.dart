import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../fleet/domain/pane_polling_mixin.dart';
import '../../fleet/domain/pane_visibility_mixin.dart';
import '../../fleet_status/data/fleet_repository.dart';
import '../data/background_jobs_repository.dart';
import '../data/cron_job_models.dart';
import '../data/job_models.dart';

/// An input to [BackgroundJobsBloc].
sealed class BackgroundJobsEvent extends Equatable {
  /// Creates an event.
  const BackgroundJobsEvent();
  @override
  List<Object?> get props => const [];
}

/// A read of both endpoints landed.
class BackgroundJobsLoaded extends BackgroundJobsEvent {
  /// What the read returned.
  final BackgroundJobsSnapshot snapshot;

  /// Creates the event.
  const BackgroundJobsLoaded( this.snapshot );
  @override
  List<Object?> get props => [ snapshot ];
}

/// One switch changed: a flip's answer, or a change event from the server.
class BackgroundJobSwitchChanged extends BackgroundJobsEvent {
  /// The switch row as the server read it back.
  final CronJob row;

  /// Creates the event.
  const BackgroundJobSwitchChanged( this.row );
  @override
  List<Object?> get props => [ row ];
}

/// A read failed on both endpoints.
class BackgroundJobsFailed extends BackgroundJobsEvent {
  /// The failure text to show.
  final String message;

  /// Creates the event.
  const BackgroundJobsFailed( this.message );
  @override
  List<Object?> get props => [ message ];
}

/// The operator pulled to refresh or tapped retry.
class BackgroundJobsRefreshRequested extends BackgroundJobsEvent {
  /// Creates the event.
  const BackgroundJobsRefreshRequested();
}

/// The Background Jobs pane's state.
class BackgroundJobsState extends Equatable {
  /// The latest read, or null before the first one lands.
  final BackgroundJobsSnapshot? snapshot;

  /// The latest whole-read failure, or null.
  final String?                 error;

  /// Creates the state; everything defaults to empty.
  const BackgroundJobsState( { this.snapshot, this.error } );

  @override
  List<Object?> get props => [ snapshot, error ];
}

/// Background Jobs: polls both job endpoints, applies switch events, runs a job, flips one.
///
/// Route-scoped, like the other pane blocs. It polls through [PanePollingMixin] while the
/// pane is visible. It listens to the socket frames it is given for
/// `cron_job_switch_changed`, and drops that subscription when it closes.
class BackgroundJobsBloc extends Bloc<BackgroundJobsEvent, BackgroundJobsState>
    with PaneVisibilityMixin<BackgroundJobsEvent, BackgroundJobsState>,
        PanePollingMixin<BackgroundJobsEvent, BackgroundJobsState> {
  final BackgroundJobsRepository _repo;
  StreamSubscription<dynamic>? _frameSub;

  // Each job's last changed switch and its change number. A read that started before a
  // change may predate it, so such rows are laid over the read's answer. A number, not a
  // clear-on-read list, because two reads can be in flight at once.
  final Map<String, ( int, CronJob )> _changed = {};
  int _changes = 0;

  // Reads are numbered as they start. A read that finishes after a newer one has landed
  // is dropped, so a slow poll cannot put back the state a Run now re-read replaced.
  int _readsStarted = 0;
  int _readLanded   = 0;

  /// Creates the bloc over [_repo]; [frames] is the app's decoded socket stream.
  BackgroundJobsBloc( this._repo, { Stream<dynamic>? frames } )
      : super( const BackgroundJobsState() ) {
    on<BackgroundJobsLoaded>( ( event, emit ) =>
        emit( BackgroundJobsState( snapshot: event.snapshot ) ) );

    on<BackgroundJobSwitchChanged>( ( event, emit ) {
      final snapshot = state.snapshot;
      if ( snapshot == null ) return;
      emit( BackgroundJobsState( snapshot: snapshot.withCronRows( [ event.row ] ), error: state.error ) );
    } );

    // A failed read keeps the rows already on screen and says why they may be old.
    on<BackgroundJobsFailed>( ( event, emit ) =>
        emit( BackgroundJobsState( snapshot: state.snapshot, error: event.message ) ) );

    on<BackgroundJobsRefreshRequested>( ( event, emit ) => pollOnce( CancelToken() ) );

    _frameSub = frames?.listen( _onFrame );
  }

  void _onFrame( Object? frame ) {
    if ( frame is! Map || frame[ "type" ] != AppConstants.eventCronJobSwitchChanged ) return;
    final row = CronJob.fromJson( frame );
    if ( row != null ) _applyRow( row );
  }

  void _applyRow( CronJob row ) {
    if ( isClosed ) return;
    _changed[ row.job ] = ( ++_changes, row );
    add( BackgroundJobSwitchChanged( row ) );
  }

  /// Reads both endpoints once.
  ///
  /// Ensures:
  ///   - adds [BackgroundJobsLoaded] on success, even a partial one, and
  ///     [BackgroundJobsFailed] when both endpoints fail
  ///   - a switch that changed during the read wins over the read's copy of it
  ///   - a read that finishes, or fails, after a newer read has landed adds nothing
  ///   - a cancelled read adds nothing; never throws
  @override
  Future<void> pollOnce( CancelToken token ) async {
    final startedAt = _changes;
    final read      = ++_readsStarted;
    try {
      final snapshot = await _repo.fetch( cancelToken: token );
      if ( read < _readLanded ) return;
      _readLanded = read;
      final newer = [
        for ( final ( number, row ) in _changed.values ) if ( number > startedAt ) row,
      ];
      if ( !isClosed ) add( BackgroundJobsLoaded( snapshot.withCronRows( newer ) ) );
    } on FleetApiException catch ( e ) {
      if ( read < _readLanded ) return;
      if ( !isClosed ) add( BackgroundJobsFailed( e.message ) );
    } on DioException catch ( e ) {
      if ( e.type == DioExceptionType.cancel || read < _readLanded ) return;
      if ( !isClosed ) add( BackgroundJobsFailed( e.message ?? e.type.name ) );
    }
  }

  /// Asks the server to start one run of [job] now, then re-reads so the tile shows it.
  ///
  /// Ensures:
  ///   - returns the server's answer as a sentence; a refusal is a result, not an error
  ///   - a transport failure comes back as a not-started result with its text
  ///   - a started run triggers one re-read
  Future<JobRunResult> runNow( String job, { String? target } ) async {
    JobRunResult result;
    try {
      result = await _repo.runNow( job, target: target );
    } on FleetApiException catch ( e ) {
      result = JobRunResult( started: false, message: e.message );
    }
    if ( result.started ) await pollOnce( CancelToken() );
    return result;
  }

  /// Turns one job on or off and adopts the row the server read back.
  ///
  /// Ensures:
  ///   - the state never holds the requested value, only what the server answered
  ///   - a 2xx without a usable row re-reads both endpoints
  ///   - on any refusal, re-reads and rethrows so the tile can show the server's sentence
  Future<void> setEnabled( String job, bool on ) async {
    try {
      final row = await _repo.setEnabled( job, on );
      if ( row == null ) {
        await pollOnce( CancelToken() );
        return;
      }
      _applyRow( row );
    } catch ( _ ) {
      await pollOnce( CancelToken() );
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    await _frameSub?.cancel();
    _frameSub = null;
    return super.close();
  }
}
