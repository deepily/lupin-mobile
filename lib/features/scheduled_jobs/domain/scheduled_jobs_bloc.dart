import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../fleet/domain/pane_polling_mixin.dart';
import '../../fleet/domain/pane_visibility_mixin.dart';
import '../../fleet_status/data/fleet_repository.dart';
import '../data/cron_job_models.dart';
import '../data/cron_job_repository.dart';

/// An input to [ScheduledJobsBloc].
sealed class ScheduledJobsEvent extends Equatable {
  /// Creates an event.
  const ScheduledJobsEvent();
  @override
  List<Object?> get props => const [];
}

/// A read of the whole list landed.
class ScheduledJobsLoaded extends ScheduledJobsEvent {
  /// The jobs from this read.
  final CronJobList list;

  /// Creates the event.
  const ScheduledJobsLoaded( this.list );
  @override
  List<Object?> get props => [ list ];
}

/// One row changed: a flip's answer, or a change event from the server.
class ScheduledJobChanged extends ScheduledJobsEvent {
  /// The row as the server read it back.
  final CronJob row;

  /// Creates the event.
  const ScheduledJobChanged( this.row );
  @override
  List<Object?> get props => [ row ];
}

/// A read of the list failed.
class ScheduledJobsFailed extends ScheduledJobsEvent {
  /// The failure text to show.
  final String message;

  /// Creates the event.
  const ScheduledJobsFailed( this.message );
  @override
  List<Object?> get props => [ message ];
}

/// The operator pulled to refresh or tapped retry.
class ScheduledJobsRefreshRequested extends ScheduledJobsEvent {
  /// Creates the event.
  const ScheduledJobsRefreshRequested();
}

/// The Scheduled Jobs pane's state.
class ScheduledJobsState extends Equatable {
  /// The latest list, or null before the first read lands.
  final CronJobList? list;

  /// The latest read failure, or null.
  final String?      error;

  /// Creates the state; everything defaults to empty.
  const ScheduledJobsState( { this.list, this.error } );

  @override
  List<Object?> get props => [ list, error ];
}

/// Scheduled Jobs: polls the switch list, applies change events and flips one switch.
///
/// Route-scoped, like the other pane blocs. It listens to the socket frames it is given for
/// `cron_job_switch_changed` and drops that subscription when it closes.
class ScheduledJobsBloc extends Bloc<ScheduledJobsEvent, ScheduledJobsState>
    with PaneVisibilityMixin<ScheduledJobsEvent, ScheduledJobsState>,
        PanePollingMixin<ScheduledJobsEvent, ScheduledJobsState> {
  final CronJobRepository _repo;
  StreamSubscription<dynamic>? _frameSub;

  // Each job's last changed row and its change number. A read that started before a
  // change may predate it, so such rows are laid over the read's answer. A number, not a
  // clear-on-read list, because two reads can be in flight at once.
  final Map<String, ( int, CronJob )> _changed = {};
  int _changes = 0;

  /// Creates the bloc over [_repo]; [frames] is the app's decoded socket stream.
  ScheduledJobsBloc( this._repo, { Stream<dynamic>? frames } )
      : super( const ScheduledJobsState() ) {
    on<ScheduledJobsLoaded>( ( event, emit ) =>
        emit( ScheduledJobsState( list: event.list ) ) );

    on<ScheduledJobChanged>( ( event, emit ) {
      final list = state.list;
      if ( list == null ) return;
      emit( ScheduledJobsState( list: list.withRows( [ event.row ] ), error: state.error ) );
    } );

    // A failed read keeps the rows already on screen and says why they may be old.
    on<ScheduledJobsFailed>( ( event, emit ) =>
        emit( ScheduledJobsState( list: state.list, error: event.message ) ) );

    on<ScheduledJobsRefreshRequested>( ( event, emit ) => pollOnce( CancelToken() ) );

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
    add( ScheduledJobChanged( row ) );
  }

  /// Reads the whole list once.
  ///
  /// Ensures:
  ///     - adds [ScheduledJobsLoaded] on success and [ScheduledJobsFailed] on failure
  ///     - a row that changed during the read wins over the read's copy of it
  ///     - a cancelled read adds nothing
  ///     - never throws
  @override
  Future<void> pollOnce( CancelToken token ) async {
    final startedAt = _changes;
    try {
      final list = await _repo.fetchJobs( cancelToken: token );
      final newer = [
        for ( final ( number, row ) in _changed.values ) if ( number > startedAt ) row,
      ];
      if ( !isClosed ) add( ScheduledJobsLoaded( list.withRows( newer ) ) );
    } on FleetApiException catch ( e ) {
      if ( !isClosed ) add( ScheduledJobsFailed( e.message ) );
    } on DioException catch ( e ) {
      if ( e.type == DioExceptionType.cancel ) return;
      if ( !isClosed ) add( ScheduledJobsFailed( e.message ?? e.type.name ) );
    }
  }

  /// Turns one job on or off and adopts the row the server read back.
  ///
  /// Ensures:
  ///     - the state never holds the requested value, only what the server answered
  ///     - a 2xx without a usable row re-reads the list
  ///     - on any refusal, re-reads the list and rethrows so the row can show the server's
  ///       sentence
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
