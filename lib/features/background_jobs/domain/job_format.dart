import '../data/cron_job_models.dart';
import '../data/job_models.dart';

// Text rules for the Background Jobs pane, the same rules as Lupin's desktop pane
// (lupin src/lupin_app/static/js/multiplexer/jobs/jobsFormat.ts and cronFormat.ts).
// Nothing here reads the clock: a time prints as the wall time in the server's ISO text,
// so the phone shows the same time as the log it points at.

/// Printed wherever a figure is null, so a missing figure never reads as zero.
const String kNotReported = "not reported";

/// The states in the order the header line counts them.
const List<JobState> kHeaderStateOrder = [
  JobState.healthy, JobState.behind, JobState.failing, JobState.silent, JobState.unknown,
];

/// The states by urgency, least urgent first; failing is the most urgent.
const List<JobState> kHealthUrgency = [
  JobState.healthy, JobState.behind, JobState.silent, JobState.unknown, JobState.failing,
];

/// The badge word for a state: the four problem states in capitals, healthy in lower case.
String stateLabel( JobState state ) =>
    state == JobState.healthy ? "healthy" : state.name.toUpperCase();

final RegExp _isoTime = RegExp( r"^(\d{4})-(\d{2})-(\d{2})T(\d{2}:\d{2})" );

/// An ISO time as HH:MM, or MM-DD HH:MM when it is not on [todayIso]'s day.
///
/// Ensures:
///   - null gives [kNotReported]; text that is not an ISO time comes back unchanged
String formatWhen( String? iso, String todayIso ) {
  if ( iso == null ) return kNotReported;
  final match = _isoTime.firstMatch( iso );
  if ( match == null ) return iso;
  final day = "${ match[ 1 ] }-${ match[ 2 ] }-${ match[ 3 ] }";
  return todayIso.startsWith( day ) ? match[ 4 ]! : "${ match[ 2 ] }-${ match[ 3 ] } ${ match[ 4 ] }";
}

/// A count with thousands commas, or [kNotReported] for null.
String formatCount( num? n ) {
  if ( n == null ) return kNotReported;
  return n.toString().replaceAllMapped( RegExp( r"\B(?=(\d{3})+(?!\d))" ), ( _ ) => "," );
}

/// An up, down or level arrow from the first point to the last; empty under two points.
String trendArrow( List<JobPoint> points ) {
  if ( points.length < 2 ) return "";
  final first = points.first.value;
  final last  = points.last.value;
  if ( last > first ) return "▲";
  return last < first ? "▼" : "=";
}

/// The header summary, such as "5 jobs: 1 healthy, 3 failing"; empty states are left out.
String headerLine( List<JobEntry> jobs ) {
  final parts = <String>[];
  for ( final state in kHeaderStateOrder ) {
    final n = jobs.where( ( j ) => j.state == state && !j.cronOnly ).length;
    if ( n > 0 ) parts.add( "$n ${ state.name }" );
  }
  final count = jobs.where( ( j ) => !j.cronOnly ).length;
  final noun  = count == 1 ? "job" : "jobs";
  return parts.isEmpty ? "$count $noun" : "$count $noun: ${ parts.join( ", " ) }";
}

/// The badge: the first state, then each other state a reason names, then schedule flags.
///
/// Ensures:
///   - a switch with no reporting entry reads "NOT REPORTING"
String badgeText( JobEntry job ) {
  if ( job.cronOnly ) return "NOT REPORTING";
  final states = [ job.state ];
  for ( final reason in job.reasons ) {
    if ( !states.contains( reason.state ) && reason.state != JobState.healthy ) states.add( reason.state );
  }
  final labels = [ for ( final s in states ) stateLabel( s ) ];
  if ( job.unscheduled ) labels.add( "UNSCHEDULED" );
  if ( job.scheduleUnverified ) labels.add( "schedule unverified" );
  return labels.join( " · " );
}

/// What the last run reads as on the collapsed tile.
///
/// Ensures:
///   - the desktop pane's words: silent, failed, login refused, skipped, found nothing
String lastRunText( JobEntry job, String todayIso ) {
  if ( job.cronOnly ) return job.cron?.schedule.isNotEmpty == true ? job.cron!.schedule : kNotReported;
  final live = job.liveness;
  if ( live != null ) {
    if ( live.up == null ) return "unit ${ live.unit } is not loaded";
    return live.up! ? "up (${ live.unit })" : "down (${ live.unit })";
  }
  if ( job.state == JobState.silent ) {
    return "SILENT, due ${ formatWhen( job.schedule?.lastDue, todayIso ) }, nothing since";
  }
  final attempt = job.lastAttempt;
  if ( attempt == null ) return job.state == JobState.unknown ? "never reported" : "no run recorded";
  final at = formatWhen( attempt.startedAt, todayIso );
  switch ( attempt.outcome ) {
    case "failed":
      return attempt.failure == null ? "$at failed" : "$at failed (${ attempt.failure })";
    case "auth_failed":
      return attempt.failure == null
          ? "$at login refused, log in again"
          : "$at login refused (${ attempt.failure }), log in again";
    case "skipped":
      return "$at skipped";
    case "clean" when job.workFoundLastRun == 0:
      return "ran $at, found nothing";
    default:
      return "$at ${ attempt.outcome }";
  }
}

/// The last finished run's time, or [kNotReported].
String lastFinishedText( JobEntry job, String todayIso ) =>
    job.lastFinishedAt == null ? kNotReported : formatWhen( job.lastFinishedAt, todayIso );

/// The collapsed tile's second line: last run, then when the last run finished.
String secondLine( JobEntry job, String todayIso ) {
  if ( job.cronOnly ) return lastRunText( job, todayIso );
  return "${ lastRunText( job, todayIso ) } · finished ${ lastFinishedText( job, todayIso ) }";
}

/// The scan figure, or empty when scan debt does not apply.
String scanText( JobEntry job ) {
  if ( !job.appliesScan ) return "";
  final debt = job.scanDebt;
  if ( debt == null ) return kNotReported;
  if ( debt.freshness != null ) return freshnessText( debt.freshness! );
  if ( debt.count == null ) return kNotReported;
  return "${ formatCount( debt.count ) } ${ trendArrow( debt.points ) }".trimRight();
}

/// "age 2 h of 36" for a refresh job's output.
String freshnessText( JobFreshness f ) {
  if ( f.ageHours == null ) return "age: $kNotReported";
  final age = f.ageHours!.round();
  return f.staleAfterHours == null ? "age $age h" : "age $age h of ${ f.staleAfterHours }";
}

/// The fix figure, or empty when fix debt does not apply.
String fixText( JobEntry job ) {
  if ( !job.appliesFix ) return "";
  final debt = job.fixDebt;
  if ( debt == null ) return "rows: $kNotReported";
  if ( debt.kind == "reported" ) {
    return debt.openReported == null
        ? "named: $kNotReported"
        : "named ${ formatCount( debt.openReported ) }, not acted on";
  }
  if ( debt.unfiled == null ) return "rows: $kNotReported";
  return "unfiled ${ formatCount( debt.unfiled ) } ${ trendArrow( debt.points ) }".trimRight();
}

/// How soon the scan debt clears, or empty with no scan debt.
String clearsText( JobEntry job ) {
  final debt = job.scanDebt;
  if ( !job.appliesScan || debt == null || debt.clearsKind == null ) return "";
  if ( debt.clearsKind == "never_at_this_rate" ) return "never at this rate";
  if ( debt.clearsKind == "not_enough_runs" ) return "not enough runs";
  final days = debt.clearsDays;
  if ( days == null ) return kNotReported;
  // A whole number prints without its ".0", as the desktop's JavaScript number does.
  final text = days == days.roundToDouble() ? days.round().toString() : days.toString();
  return text == "1" ? "1 day" : "$text days";
}

/// The figures line, such as "Scan: 19 ▼ · Fix: unfiled 0", from the figures that apply.
String figuresLine( JobEntry job ) {
  final parts = [
    for ( final ( label, text ) in [ ( "Scan", scanText( job ) ), ( "Fix", fixText( job ) ), ( "Clears", clearsText( job ) ) ] )
      if ( text.isNotEmpty ) "$label: $text",
  ];
  return parts.join( " · " );
}

/// Every null figure the tile must name, so a missing figure is never read as zero.
///
/// Ensures:
///   - a debt that does not apply is skipped: it is absent, not unreported
List<String> notReportedNames( JobEntry job ) {
  final names = <String>[];
  if ( job.lastFinishedAt == null ) names.add( "last finished run" );
  if ( job.liveness == null && job.appliesScan ) {
    final debt = job.scanDebt;
    if ( debt == null ) {
      names.add( "scan debt" );
    } else if ( debt.freshness == null ) {
      if ( debt.count == null ) names.add( "scan debt count" );
      if ( debt.neverChecked == null ) names.add( "never checked" );
      if ( debt.drainedLastRun == null ) names.add( "drained last run" );
      if ( debt.arrivedLastInterval == null ) names.add( "arrived last interval" );
    }
  }
  if ( job.appliesFix ) {
    final debt = job.fixDebt;
    if ( debt == null ) {
      names.add( "fix debt" );
    } else if ( debt.kind == "rows" ) {
      if ( debt.unfiled == null ) names.add( "unfiled rows" );
      if ( debt.openNow == null ) names.add( "open rows" );
      if ( debt.closedInWindow == null ) names.add( "rows closed in window" );
    } else if ( debt.openReported == null ) {
      names.add( "named pile" );
    }
  }
  return names;
}

/// Grace in words, such as "30 minutes"; seconds win when both are set.
String graceText( JobEntry job ) {
  final s = job.schedule;
  if ( s == null ) return kNotReported;
  if ( s.graceSeconds != null ) return "${ s.graceSeconds } seconds";
  return s.graceMinutes == null ? kNotReported : "${ s.graceMinutes } minutes";
}

/// How often an alert may repeat, such as "every 1 h" or "every 10 min".
String notifyIntervalText( JobEntry job ) {
  final secs = job.notifyIntervalSeconds;
  if ( secs == null ) return kNotReported;
  if ( secs % 3600 == 0 ) return "every ${ secs ~/ 3600 } h";
  if ( secs % 60 == 0 ) return "every ${ secs ~/ 60 } min";
  return "every $secs s";
}

/// The switch's state as the desktop prints it, in capitals: on, off or unknown.
String switchStateText( bool? enabled ) => switch ( enabled ) {
  true  => "ON",
  false => "OFF",
  null  => "UNKNOWN",
};

/// When the job reads its switch, in words.
String switchReadsText( CronJob row ) => switch ( row.reads ) {
  "run"  => "reads its switch at each run",
  "tick" => "reads its switch every tick",
  _      => row.honoured ? "reads its switch" : "does not read its switch yet",
};

/// Who last flipped the switch and when, or [kNotReported].
String switchChangedText( CronJob row ) {
  final by = row.lastChangedBy;
  final at = row.lastChangedAt;
  if ( by == null || at == null ) return kNotReported;
  final short = at.length > 16 ? at.substring( 0, 16 ) : at;
  return "$by, ${ short.replaceFirst( "T", " " ) }";
}

/// "off while <host> is off" for a job inside a switched-off host's tick, else null.
String? switchInsideText( CronJob row, List<CronJob> rows ) {
  final inside = row.inside;
  if ( inside == null ) return null;
  final hostOff = rows.any( ( h ) => h.job == inside && h.enabled == false );
  return hostOff ? "off while $inside is off" : null;
}

/// Shown when the job's switch was edited outside the endpoint.
const String kSwitchDriftText = "changed outside the endpoint";

/// Shown when the switch's key is missing or holds neither true nor false.
const String kSwitchUnreadableText =
    "switch unreadable: the key is missing from the configuration file or holds neither true nor false";

/// The sort keys the pane offers.
enum JobSortKey {
  /// Title A to Z, then target.
  service,

  /// By [kHealthUrgency], healthy at one end and failing at the other.
  status,

  /// By the last attempt's start time, a job that never ran oldest.
  lastRun,
}

/// A sort pick: a key and a direction, or no key for the default order.
class JobSort {
  /// The key, or null for the default order.
  final JobSortKey? key;

  /// False reverses the key's own order.
  final bool        ascending;

  /// Creates a sort pick.
  const JobSort( { this.key, this.ascending = true } );

  /// The default order: title A to Z, then target.
  static const JobSort byDefault = JobSort();

  @override
  bool operator ==( Object other ) => other is JobSort && other.key == key && other.ascending == ascending;

  @override
  int get hashCode => Object.hash( key, ascending );
}

// Case is ignored, as the desktop's localeCompare does; the raw text breaks a tie.
int _caseless( String a, String b ) {
  final c = a.toLowerCase().compareTo( b.toLowerCase() );
  return c != 0 ? c : a.compareTo( b );
}

int _defaultCompare( JobEntry a, JobEntry b ) {
  final byTitle = _caseless( a.title, b.title );
  return byTitle != 0 ? byTitle : _caseless( a.target ?? "", b.target ?? "" );
}

int _attemptMillis( JobEntry j ) {
  final started = j.lastAttempt?.startedAt;
  if ( started == null ) return -1;
  return DateTime.tryParse( started )?.millisecondsSinceEpoch ?? -1;
}

int _compareBy( JobSortKey key, JobEntry a, JobEntry b ) => switch ( key ) {
  JobSortKey.service => _defaultCompare( a, b ),
  JobSortKey.status  => kHealthUrgency.indexOf( a.state ) - kHealthUrgency.indexOf( b.state ),
  JobSortKey.lastRun => _attemptMillis( a ).compareTo( _attemptMillis( b ) ),
};

/// The jobs in [sort]'s order; the input is kept.
///
/// Ensures:
///   - with no key, title A to Z then target, ignoring case
///   - with a key, that order, reversed when not ascending, ties in the default order
List<JobEntry> sortJobs( List<JobEntry> jobs, [ JobSort sort = JobSort.byDefault ] ) {
  final key  = sort.key;
  final sign = sort.ascending ? 1 : -1;
  return [ ...jobs ]..sort( ( a, b ) {
    if ( key == null ) return _defaultCompare( a, b );
    final c = sign * _compareBy( key, a, b );
    return c != 0 ? c : _defaultCompare( a, b );
  } );
}
