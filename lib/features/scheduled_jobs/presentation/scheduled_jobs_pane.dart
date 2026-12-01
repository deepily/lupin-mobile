import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/testing/test_keys.dart';
import '../../fleet_status/data/fleet_repository.dart';
import '../data/cron_job_models.dart';
import '../domain/scheduled_jobs_bloc.dart';

/// Scheduled Jobs: one row per cron job with its on/off switch.
///
/// Every login sees the states. Only an administrator login gets a working switch, because
/// the server's `caller_is_admin` decides and it refuses everyone else with a 403. Turning
/// off an alarm job asks first, since its being off silences what would report it.
class ScheduledJobsPane extends StatefulWidget {
  /// Creates the pane; a [ScheduledJobsBloc] must be provided above it.
  const ScheduledJobsPane( { super.key } );

  @override
  State<ScheduledJobsPane> createState() => _ScheduledJobsPaneState();
}

class _ScheduledJobsPaneState extends State<ScheduledJobsPane> {
  // Held because `context.read` can throw inside `dispose()`.
  late final ScheduledJobsBloc _bloc;

  // The jobs with a write in flight, and each job's last refusal.
  final Set<String>         _busy    = {};
  final Map<String, String> _refused = {};

  @override
  void initState() {
    super.initState();
    _bloc = context.read<ScheduledJobsBloc>()..startPolling();
    _bloc.onPaneVisible();
  }

  @override
  void dispose() {
    _bloc.onPaneHidden();
    super.dispose();
  }

  Future<void> _flip( CronJob job, bool on ) async {
    if ( !on && job.alarm && !await _confirmAlarmOff( job ) ) return;
    if ( !mounted ) return;
    setState( () { _busy.add( job.job ); _refused.remove( job.job ); } );
    try {
      await _bloc.setEnabled( job.job, on );
    } on FleetApiException catch ( e ) {
      if ( mounted ) setState( () => _refused[ job.job ] = e.message );
    } finally {
      if ( mounted ) setState( () => _busy.remove( job.job ) );
    }
  }

  Future<bool> _confirmAlarmOff( CronJob job ) async {
    final ok = await showDialog<bool>(
      context : context,
      builder : ( dialogContext ) => AlertDialog(
        title   : Text( "Turn off ${ job.title }?" ),
        content : const Text( "Turning this off also silences what would report it." ),
        actions : [
          TextButton(
            onPressed : () => Navigator.of( dialogContext ).pop( false ),
            child     : const Text( "Cancel" ),
          ),
          FilledButton(
            key       : const Key( TestKeys.scheduledJobsConfirmOff ),
            onPressed : () => Navigator.of( dialogContext ).pop( true ),
            child     : const Text( "Turn off" ),
          ),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build( BuildContext context ) {
    return BlocBuilder<ScheduledJobsBloc, ScheduledJobsState>(
      builder: ( context, state ) {
        final list = state.list;

        if ( list == null && state.error == null ) {
          return const Center( child: CircularProgressIndicator() );
        }

        return RefreshIndicator(
          onRefresh : () async => _bloc.add( const ScheduledJobsRefreshRequested() ),
          child     : ListView(
            key     : const Key( TestKeys.scheduledJobsList ),
            physics : const AlwaysScrollableScrollPhysics(),
            children : [
              if ( state.error != null ) ..._failure( context, state.error! ),
              if ( list != null && list.jobs.isEmpty )
                const ListTile( title: Text( "No scheduled jobs" ) ),
              if ( list != null && list.jobs.isNotEmpty && !list.callerIsAdmin )
                const ListTile(
                  key   : Key( TestKeys.scheduledJobsAdminOnly ),
                  title : Text( "Read only. Only an administrator can flip these switches." ),
                ),
              if ( list != null )
                for ( final job in list.jobs ) _row( context, list, job ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _failure( BuildContext context, String error ) => [
    ListTile(
      key      : const Key( TestKeys.scheduledJobsError ),
      leading  : Icon( Icons.signal_wifi_off, color: Theme.of( context ).colorScheme.error ),
      title    : Text( error ),
      trailing : TextButton(
        onPressed : () => _bloc.add( const ScheduledJobsRefreshRequested() ),
        child     : const Text( "Retry" ),
      ),
    ),
  ];

  Widget _row( BuildContext context, CronJobList list, CronJob job ) {
    final errorColor = Theme.of( context ).colorScheme.error;
    final unreadable = job.honoured && job.enabled == null;
    final canFlip    = list.callerIsAdmin && job.honoured && job.enabled != null
        && !_busy.contains( job.job );
    final state      = switch ( job.enabled ) { true => "ON", false => "OFF", null => "UNKNOWN" };
    final changedAt  = job.lastChangedAt?.replaceFirst( "T", " " );
    final refusal    = _refused[ job.job ];

    return SwitchListTile(
      key       : Key( "${ TestKeys.scheduledJobsSwitchPrefix }${ job.job }" ),
      title     : Text( job.title ),
      value     : job.enabled ?? false,
      onChanged : canFlip ? ( on ) => _flip( job, on ) : null,
      subtitle  : Column(
        crossAxisAlignment : CrossAxisAlignment.start,
        children           : [
          Text( "$state · ${ job.schedule }",
              key: Key( "${ TestKeys.scheduledJobsStatePrefix }${ job.job }" ) ),
          if ( job.lastChangedBy != null && changedAt != null )
            Text( "Changed by ${ job.lastChangedBy }, "
                "${ changedAt.length > 16 ? changedAt.substring( 0, 16 ) : changedAt }" ),
          if ( !job.honoured ) const Text( "Does not read its switch yet" ),
          if ( unreadable )
            Text( "Switch unreadable in the configuration file", style: TextStyle( color: errorColor ) ),
          if ( job.drift ) const Text( "Changed outside the app" ),
          if ( list.isOffWithHost( job ) ) Text( "Off while ${ job.inside } is off" ),
          if ( refusal != null )
            Text( refusal,
                key   : Key( "${ TestKeys.scheduledJobsRefusalPrefix }${ job.job }" ),
                style : TextStyle( color: errorColor ) ),
        ],
      ),
    );
  }
}
