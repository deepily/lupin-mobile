import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/testing/test_keys.dart';
import '../../../shared/widgets/confirm_sheet.dart';
import '../../fleet/presentation/pane_visibility_binding.dart';
import '../../fleet_status/data/fleet_repository.dart';
import '../data/job_models.dart';
import '../domain/background_jobs_bloc.dart';
import '../domain/job_alert.dart';
import '../domain/job_format.dart';
import 'job_tile.dart';

/// Background Jobs: every job's health, its switch and Run now, one two-line tile each.
///
/// Every login sees the states. Run now shows only for the operator's login, and the switch
/// works only for an administrator login. The server decides both and refuses everyone
/// else. Turning off an alarm job asks first, since it silences what would report it.
///
/// Opened from a job alert, it scrolls to the job [focus] names and expands it, once.
class BackgroundJobsPane extends StatefulWidget {
  /// The job to scroll to and expand when the first read lands, or null for the top.
  final JobAlert? focus;

  /// Creates the pane; a [BackgroundJobsBloc] must be provided above it.
  const BackgroundJobsPane( { super.key, this.focus } );

  @override
  State<BackgroundJobsPane> createState() => _BackgroundJobsPaneState();
}

class _BackgroundJobsPaneState extends State<BackgroundJobsPane>
    with PaneVisibilityBinding<BackgroundJobsPane, BackgroundJobsBloc> {
  JobSort                   _sort    = JobSort.byDefault;
  final Set<String>         _open    = {};
  final Set<String>         _busy    = {};
  final Map<String, String> _runs    = {};
  final Map<String, String> _refused = {};

  // The focus is applied once, on the first read that holds rows; later reads leave it alone.
  late bool                 _focusPending = widget.focus != null;
  final GlobalKey           _focusKey     = GlobalKey();
  String?                   _focusJobKey;

  // Finds the job the alert names in [shot], or the job holding the named target, opens
  // it, and scrolls it into view next frame.
  void _applyFocus( BackgroundJobsSnapshot shot ) {
    if ( !_focusPending || shot.jobs.isEmpty ) return;
    _focusPending = false;
    // A target is shown inside its job's tile, so an alert naming one opens that job.
    final alert = widget.focus!;
    final hit   = shot.jobs.where( alert.matches ).firstOrNull
        ?? shot.jobs.where( ( j ) => j.targets.any( alert.matches ) ).firstOrNull;
    if ( hit == null ) return;
    _focusJobKey = hit.key;
    _open.add( _focusJobKey! );
    WidgetsBinding.instance.addPostFrameCallback( ( _ ) {
      final target = _focusKey.currentContext;
      if ( target != null ) Scrollable.ensureVisible( target, duration: const Duration( milliseconds: 250 ) );
    } );
  }

  @override
  void startPaneBloc( BackgroundJobsBloc bloc ) => bloc.startPolling();

  Future<void> _runNow( JobEntry job ) async {
    setState( () { _busy.add( job.key ); _runs[ job.key ] = "Starting…"; } );
    final result = await paneBloc.runNow( job.job, target: job.target );
    if ( !mounted ) return;
    setState( () { _busy.remove( job.key ); _runs[ job.key ] = result.message; } );
  }

  Future<void> _flip( JobEntry job, bool on ) async {
    if ( !on && job.cron!.alarm && !await _confirmAlarmOff( job ) ) return;
    if ( !mounted ) return;
    setState( () { _busy.add( job.key ); _refused.remove( job.job ); } );
    try {
      await paneBloc.setEnabled( job.job, on );
    } on FleetApiException catch ( e ) {
      if ( mounted ) setState( () => _refused[ job.job ] = e.message );
    } finally {
      if ( mounted ) setState( () => _busy.remove( job.key ) );
    }
  }

  Future<bool> _confirmAlarmOff( JobEntry job ) {
    return showConfirmSheet(
      context,
      sheetKey : const Key( TestKeys.backgroundJobsConfirmSheet ),
      icon     : Icons.notifications_off_outlined,
      title    : "Turn off ${ job.title }?",
      subtitle : "Turning this off also silences what would report it.",
      noKey    : const Key( TestKeys.backgroundJobsConfirmNo ),
      noLabel  : "Cancel",
      yesKey   : const Key( TestKeys.backgroundJobsConfirmOff ),
      yesLabel : "Turn off",
    );
  }

  @override
  Widget build( BuildContext context ) {
    return BlocBuilder<BackgroundJobsBloc, BackgroundJobsState>(
      builder: ( context, state ) {
        final shot = state.snapshot;
        if ( shot == null && state.error == null ) {
          return const Center( child: CircularProgressIndicator() );
        }
        final today = shot?.generatedAt ?? "";
        if ( shot != null ) _applyFocus( shot );
        return RefreshIndicator(
          onRefresh : () => paneBloc.pollOnce( CancelToken() ),
          child     : ListView(
            key         : const Key( TestKeys.backgroundJobsList ),
            physics     : const AlwaysScrollableScrollPhysics(),
            // A focused tile far down must be built before it can be scrolled to.
            cacheExtent : _focusJobKey != null ? 100000 : null,
            children : [
              if ( shot != null ) _header( context, shot ),
              if ( state.error != null ) _failure( context, state.error! ),
              if ( shot != null )
                for ( final ( i, problem ) in shot.problems.indexed )
                  ListTile(
                    key     : Key( "${ TestKeys.backgroundJobsProblemPrefix }$i" ),
                    leading : Icon( Icons.warning_amber, color: Theme.of( context ).colorScheme.error ),
                    title   : Text( problem ),
                  ),
              if ( shot != null && shot.jobs.isEmpty ) const ListTile( title: Text( "No background jobs" ) ),
              if ( shot != null )
                for ( final job in sortJobs( shot.jobs, _sort ) )
                  JobTile(
                    key       : job.key == _focusJobKey ? _focusKey : null,
                    job       : job,
                    todayIso  : today,
                    cronRows  : shot.cronRows,
                    expanded  : _open.contains( job.key ),
                    onToggle  : () => setState( () =>
                        _open.contains( job.key ) ? _open.remove( job.key ) : _open.add( job.key ) ),
                    canRun    : shot.callerIsOperator,
                    canFlip   : shot.callerIsAdmin,
                    busy      : _busy.contains( job.key ),
                    runStatus : _runs[ job.key ],
                    refusal   : _refused[ job.job ],
                    onRunNow  : () => _runNow( job ),
                    onFlip    : ( on ) => _flip( job, on ),
                  ),
              if ( shot != null && ( shot.reportingOff ?? 0 ) > 0 ) _reportingOffLine( context, shot.reportingOff! ),
            ],
          ),
        );
      },
    );
  }

  // The desktop's closing line: how many jobs the server leaves out because reporting is off.
  Widget _reportingOffLine( BuildContext context, int off ) => Padding(
    padding : const EdgeInsets.fromLTRB( 16, 12, 16, 24 ),
    child   : Text(
      "$off ${ off == 1 ? "job has" : "jobs have" } reporting switched off",
      key   : const Key( TestKeys.backgroundJobsReportingOff ),
      style : Theme.of( context ).textTheme.bodySmall,
    ),
  );

  Widget _header( BuildContext context, BackgroundJobsSnapshot shot ) {
    final theme    = Theme.of( context );
    // As the desktop header: every listed row, and how many switches are off.
    final listed   = shot.jobs.length;
    final off      = shot.cronRows.where( ( r ) => r.enabled == false ).length;
    final count    = "$listed ${ listed == 1 ? "job" : "jobs" }${ off > 0 ? " ($off off)" : "" }";
    final summary  = headerLine( shot.jobs );
    final colon    = summary.indexOf( ": " );
    return Padding(
      padding : const EdgeInsets.fromLTRB( 16, 8, 4, 4 ),
      child   : Row( children: [
        Expanded(
          child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text( count, key: const Key( TestKeys.backgroundJobsCount ), style: theme.textTheme.titleMedium ),
            Text( colon < 0 ? "" : summary.substring( colon + 2 ),
                key: const Key( TestKeys.backgroundJobsSummary ), style: theme.textTheme.bodySmall ),
          ] ),
        ),
        PopupMenuButton<JobSort>(
          key          : const Key( TestKeys.backgroundJobsSort ),
          icon         : const Icon( Icons.sort ),
          tooltip      : "Sort",
          initialValue : _sort,
          onSelected   : ( sort ) => setState( () => _sort = sort ),
          itemBuilder  : ( _ ) => [
            const PopupMenuItem( value: JobSort.byDefault, child: Text( "Default (A to Z)" ) ),
            for ( final ( key, name ) in const [
              ( JobSortKey.service, "Service" ), ( JobSortKey.status, "Status" ), ( JobSortKey.lastRun, "Last run" ),
            ] ) ...[
              PopupMenuItem( value: JobSort( key: key ), child: Text( "$name, ascending" ) ),
              PopupMenuItem( value: JobSort( key: key, ascending: false ), child: Text( "$name, descending" ) ),
            ],
          ],
        ),
      ] ),
    );
  }

  Widget _failure( BuildContext context, String error ) => ListTile(
    key      : const Key( TestKeys.backgroundJobsError ),
    leading  : Icon( Icons.signal_wifi_off, color: Theme.of( context ).colorScheme.error ),
    title    : Text( error ),
    trailing : TextButton(
      onPressed : () => paneBloc.add( const BackgroundJobsRefreshRequested() ),
      child     : const Text( "Retry" ),
    ),
  );
}
