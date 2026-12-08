import 'package:flutter/material.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/testing/test_keys.dart';
import '../../docs/data/doc_link.dart';
import '../../docs/data/doc_repository.dart';
import '../../docs/presentation/doc_link_tap.dart';
import '../data/cron_job_models.dart';
import '../data/job_models.dart';
import '../domain/job_format.dart';

/// The state colours of the desktop pane; the state is always written as text too.
const Map<JobState, Color> kJobStateColors = {
  JobState.unknown : Color( 0xFF6C757D ),
  JobState.silent  : Color( 0xFF6F42C1 ),
  JobState.failing : Color( 0xFFDC3545 ),
  JobState.behind  : Color( 0xFFFD7E14 ),
  JobState.healthy : Color( 0xFF198754 ),
};

/// The colour of a strip entry: an attempt's outcome mapped to the nearest state.
Color stripColor( String outcome ) => switch ( outcome ) {
  "clean" || "carried"     => kJobStateColors[ JobState.healthy ]!,
  "failed" || "auth_failed" => kJobStateColors[ JobState.failing ]!,
  "missed"                 => kJobStateColors[ JobState.silent ]!,
  _                        => kJobStateColors[ JobState.unknown ]!,
};

/// One job as a two-line tile that expands in place to show every block of its detail.
///
/// The tile only draws. The pane owns which tiles are open and which writes are in flight.
/// It also owns what the last Run now or flip came back with, and passes all of it in.
class JobTile extends StatelessWidget {
  /// The job, with its switch when it has one.
  final JobEntry      job;

  /// The day the times are printed against, as an ISO text.
  final String        todayIso;

  /// Every switch row, so a job inside another's tick can say its host is off.
  final List<CronJob> cronRows;

  /// True when the detail is shown.
  final bool          expanded;

  /// Called when the tile's head is tapped.
  final VoidCallback  onToggle;

  /// True for the operator's login; with [JobEntry.runnable] it shows Run now.
  final bool          canRun;

  /// True for an administrator login; it enables the switch.
  final bool          canFlip;

  /// True while a Run now or a flip for this job is in flight.
  final bool          busy;

  /// The last Run now answer for this job, or null.
  final String?       runStatus;

  /// The last flip refusal for this job, or null.
  final String?       refusal;

  /// Called when Run now is pressed.
  final VoidCallback? onRunNow;

  /// Called with the requested value when the switch is flipped.
  final ValueChanged<bool>? onFlip;

  /// Creates a tile.
  const JobTile( {
    super.key,
    required this.job,
    required this.todayIso,
    required this.expanded,
    required this.onToggle,
    this.cronRows = const [],
    this.canRun = false,
    this.canFlip = false,
    this.busy = false,
    this.runStatus,
    this.refusal,
    this.onRunNow,
    this.onFlip,
  } );

  @override
  Widget build( BuildContext context ) {
    final theme   = Theme.of( context );
    final color   = kJobStateColors[ job.state ]!;
    final service = job.target == null ? job.title : "${ job.title } · ${ job.target }";
    return Column(
      key      : Key( "${ TestKeys.backgroundJobsTilePrefix }${ job.key }" ),
      children : [
        InkWell(
          onTap : onToggle,
          child : Padding(
            padding : const EdgeInsets.symmetric( horizontal: 16, vertical: 8 ),
            child   : Column(
              crossAxisAlignment : CrossAxisAlignment.start,
              children           : [
                Row( children: [
                  Text( "●", style: TextStyle( color: color ) ),
                  const SizedBox( width: 8 ),
                  Expanded(
                    child: Text( service, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall ),
                  ),
                  const SizedBox( width: 8 ),
                  Flexible(
                    child: Text( badgeText( job ),
                        key       : Key( "${ TestKeys.backgroundJobsBadgePrefix }${ job.key }" ),
                        maxLines  : 1,
                        overflow  : TextOverflow.ellipsis,
                        textAlign : TextAlign.end,
                        style     : theme.textTheme.labelSmall?.copyWith( color: color ) ),
                  ),
                ] ),
                Row( children: [
                  const SizedBox( width: 18 ),
                  Expanded(
                    child: Text( secondLine( job, todayIso ),
                        key      : Key( "${ TestKeys.backgroundJobsLineTwoPrefix }${ job.key }" ),
                        maxLines : 1,
                        overflow : TextOverflow.ellipsis,
                        style    : theme.textTheme.bodySmall ),
                  ),
                  Icon( expanded ? Icons.expand_less : Icons.expand_more, size: 20 ),
                ] ),
              ],
            ),
          ),
        ),
        if ( expanded ) _detail( context ),
        const Divider( height: 1 ),
      ],
    );
  }

  Widget _detail( BuildContext context ) {
    final theme  = Theme.of( context );
    final small  = theme.textTheme.bodySmall;
    final label  = theme.textTheme.labelMedium;
    Widget block( String title, List<Widget> lines, { Key? key } ) => Padding(
      key     : key,
      padding : const EdgeInsets.only( top: 8 ),
      child   : Column( crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text( title, style: label ),
        ...lines,
      ] ),
    );
    Text line( String text ) => Text( text, style: small );

    final figures   = figuresLine( job );
    final schedule  = job.schedule;
    final row       = job.cron;
    final names     = notReportedNames( job );
    final showRun   = canRun && job.runnable;

    return Padding(
      key     : Key( "${ TestKeys.backgroundJobsDetailPrefix }${ job.key }" ),
      padding : const EdgeInsets.fromLTRB( 34, 0, 16, 12 ),
      child   : Column( crossAxisAlignment: CrossAxisAlignment.start, children: [
        if ( job.description.isNotEmpty ) line( job.description ),
        if ( job.cronOnly ) line( "No run reports for this job: reporting is switched off." ),
        if ( figures.isNotEmpty ) block( "Figures", [ line( figures ) ] ),
        if ( !job.cronOnly && job.reasons.isNotEmpty )
          block( "Reasons", [ for ( final r in job.reasons ) line( r.text ) ] ),
        if ( !job.cronOnly && job.unknownReason != null )
          block( "Why unknown", [ line( job.unknownReason! ) ] ),
        if ( !job.cronOnly && job.liveness == null ) block( "Last attempts", [ _strip() ] ),
        if ( !job.cronOnly )
          block( "Schedule", [
            line( schedule == null || schedule.entries.isEmpty ? kNotReported : schedule.entries.join( "; " ) ),
            line( "Next due ${ formatWhen( schedule?.nextDue, todayIso ) }, "
                "last due ${ formatWhen( schedule?.lastDue, todayIso ) }" ),
            line( "Grace ${ graceText( job ) }; alerts ${ notifyIntervalText( job ) }" ),
            if ( job.unscheduled ) line( "UNSCHEDULED" ),
            if ( job.scheduleUnverified ) line( "schedule unverified" ),
          ] ),
        if ( row != null ) block( "Switch", _switchLines( context, row ) ),
        if ( showRun ) block( "Run now", [
          Align(
            alignment : Alignment.centerLeft,
            child     : FilledButton.tonal(
              key       : Key( "${ TestKeys.backgroundJobsRunNowPrefix }${ job.key }" ),
              onPressed : busy ? null : onRunNow,
              child     : const Text( "Run now" ),
            ),
          ),
          if ( runStatus != null )
            Text( runStatus!, key: Key( "${ TestKeys.backgroundJobsRunStatusPrefix }${ job.key }" ), style: small ),
        ] ),
        if ( job.targets.isNotEmpty ) block( "Targets", [
          for ( final t in job.targets )
            Row( children: [
              Text( "●", style: TextStyle( color: kJobStateColors[ t.state ] ) ),
              const SizedBox( width: 6 ),
              Expanded( child: Text( "${ t.target ?? t.title }: ${ lastRunText( t, todayIso ) }",
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: small ) ),
            ] ),
        ] ),
        if ( !job.cronOnly ) block( "Evidence", job.evidence.isEmpty
            ? [ line( kNotReported ) ]
            : [ for ( final e in job.evidence ) _link( context, e, e.label == e.detail ? e.label : "${ e.label }: ${ e.detail }" ) ] ),
        if ( !job.cronOnly ) block( "People", [
          line( "Owner: ${ job.owner.isEmpty ? kNotReported : job.owner }" ),
          line( "Told: ${ job.audience.isEmpty ? "the owner" : job.audience.join( ", " ) }" ),
          for ( final r in job.rows ) _link( context, r, r.label ),
        ] ),
        if ( !job.cronOnly ) block( "Not reported",
            [ line( names.isEmpty ? "Every figure was reported." : names.join( ", " ) ) ],
            key: Key( "${ TestKeys.backgroundJobsNotReportedPrefix }${ job.key }" ) ),
      ] ),
    );
  }

  // A link line opens its href the way other panes' links do. With no href, or one the
  // shared opener would ignore, it is plain text, so nothing looks tappable that is not.
  Widget _link( BuildContext context, JobLink link, String text ) {
    final theme = Theme.of( context );
    final href  = link.href;
    final kind  = href == null ? null : classifyDocHref( href );
    if ( href == null || kind == null || !( kind.isFetchable || kind.kind == DocLinkKind.external ) ) {
      return Text( text, style: theme.textTheme.bodySmall );
    }
    return InkWell(
      key   : Key( "${ TestKeys.backgroundJobsLinkPrefix }${ job.key }.${ link.detail }" ),
      onTap : () => openMarkdownHref(
        context    : context,
        href       : href,
        repository : ServiceLocator.maybeGet<DocRepository>(),
      ),
      child : Text( text, style: theme.textTheme.bodySmall?.copyWith(
        color      : theme.colorScheme.primary,
        decoration : TextDecoration.underline,
      ) ),
    );
  }

  // The last attempts as small dots; a missed run is a hollow dot, never skipped.
  Widget _strip() {
    if ( job.strip.isEmpty ) return const Text( kNotReported );
    return Wrap( spacing: 4, children: [
      for ( final s in job.strip )
        Tooltip(
          message : "${ formatWhen( s.at, todayIso ) } ${ s.outcome }",
          child   : Container(
            width      : 10,
            height     : 10,
            decoration : BoxDecoration(
              shape  : BoxShape.circle,
              color  : s.outcome == "missed" ? null : stripColor( s.outcome ),
              border : Border.all( color: stripColor( s.outcome ), width: 1.5 ),
            ),
          ),
        ),
    ] );
  }

  List<Widget> _switchLines( BuildContext context, CronJob row ) {
    final small      = Theme.of( context ).textTheme.bodySmall;
    final errorColor = Theme.of( context ).colorScheme.error;
    final unreadable = row.honoured && row.enabled == null;
    final enabled    = canFlip && row.honoured && row.enabled != null && !busy;
    final inside     = switchInsideText( row, cronRows );
    return [
      Row( children: [
        Expanded(
          child: Text( "${ switchStateText( row.enabled ) } · ${ row.schedule }", style: small ),
        ),
        Switch(
          key       : Key( "${ TestKeys.backgroundJobsSwitchPrefix }${ row.job }" ),
          value     : row.enabled ?? false,
          onChanged : enabled ? onFlip : null,
        ),
      ] ),
      Text( "Changed: ${ switchChangedText( row ) }", style: small ),
      Text( switchReadsText( row ), style: small ),
      if ( row.drift ) Text( kSwitchDriftText, style: small ),
      if ( unreadable ) Text( kSwitchUnreadableText, style: small?.copyWith( color: errorColor ) ),
      if ( inside != null ) Text( inside, style: small ),
      if ( !canFlip )
        Text( "Read-only: only an administrator can flip this switch.",
            key: Key( "${ TestKeys.backgroundJobsReadOnlyPrefix }${ row.job }" ), style: small ),
      if ( refusal != null )
        Text( refusal!, key: Key( "${ TestKeys.backgroundJobsRefusalPrefix }${ row.job }" ),
            style: small?.copyWith( color: errorColor ) ),
    ];
  }
}
