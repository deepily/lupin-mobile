import 'package:equatable/equatable.dart';

import '../../../core/utils/json_fields.dart';
import 'cron_job_models.dart';

/// A job's health, as the server decided it; the phone never computes one.
enum JobState {
  /// No usable report, or a liveness unit that is not loaded.
  unknown,

  /// A run was due and none arrived.
  silent,

  /// The last attempts failed.
  failing,

  /// The job runs but its debt grows or sits undrained.
  behind,

  /// Nothing above is true.
  healthy;

  /// Reads the wire value; anything unrecognised is [unknown].
  static JobState parse( Object? value ) =>
      JobState.values.firstWhere( ( s ) => s.name == value, orElse: () => JobState.unknown );
}

/// One true health rule, in plain words, with the state that rule gives on its own.
class JobReason extends Equatable {
  /// The state this rule would give alone.
  final JobState state;

  /// The rule's id, such as `failing` or `fix_piling`.
  final String   rule;

  /// The sentence the pane shows.
  final String   text;

  /// Creates a reason.
  const JobReason( { required this.state, required this.rule, required this.text } );

  /// Reads one reason; a non-map or a reason without text is null.
  static JobReason? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final text = nonEmptyString( json[ "text" ] );
    if ( text == null ) return null;
    return JobReason(
      state : JobState.parse( json[ "state" ] ),
      rule  : nonEmptyString( json[ "rule" ] ) ?? "",
      text  : text,
    );
  }

  @override
  List<Object?> get props => [ state, rule, text ];
}

/// The last attempt the job recorded, finished or not.
class JobAttempt extends Equatable {
  /// When it began, as the server's ISO-8601 text.
  final String  startedAt;

  /// When it ended, or null while it runs or when not reported.
  final String? finishedAt;

  /// What started it, such as `cron`, `boot` or `hand`.
  final String? trigger;

  /// `clean`, `carried`, `failed`, `auth_failed`, `skipped` or `disabled`.
  final String  outcome;

  /// The stage it stopped at, or null.
  final String? stage;

  /// The failure's short code, or null.
  final String? failure;

  /// The job's own sentence about the attempt, or null.
  final String? evidence;

  /// Creates an attempt.
  const JobAttempt( {
    required this.startedAt,
    required this.outcome,
    this.finishedAt,
    this.trigger,
    this.stage,
    this.failure,
    this.evidence,
  } );

  /// Reads an attempt; null when the body has no start time.
  static JobAttempt? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final started = nonEmptyString( json[ "started_at" ] );
    if ( started == null ) return null;
    return JobAttempt(
      startedAt  : started,
      finishedAt : nonEmptyString( json[ "finished_at" ] ),
      trigger    : nonEmptyString( json[ "trigger" ] ),
      outcome    : nonEmptyString( json[ "outcome" ] ) ?? "",
      stage      : nonEmptyString( json[ "stage" ] ),
      failure    : nonEmptyString( json[ "failure" ] ),
      evidence   : nonEmptyString( json[ "evidence" ] ),
    );
  }

  @override
  List<Object?> get props => [ startedAt, finishedAt, trigger, outcome, stage, failure, evidence ];
}

/// One entry of the last-attempts strip; `missed` marks a due run that never came.
class JobStripEntry extends Equatable {
  /// When the attempt began, or when the missed run was due.
  final String at;

  /// An attempt outcome, or `missed`.
  final String outcome;

  /// Creates an entry.
  const JobStripEntry( { required this.at, required this.outcome } );

  /// Reads an entry; null when either field is missing.
  static JobStripEntry? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final at      = nonEmptyString( json[ "at" ] );
    final outcome = nonEmptyString( json[ "outcome" ] );
    if ( at == null || outcome == null ) return null;
    return JobStripEntry( at: at, outcome: outcome );
  }

  @override
  List<Object?> get props => [ at, outcome ];
}

/// One point of a debt series: a count for scan debt, a running total for fix debt.
class JobPoint extends Equatable {
  /// When the value was read.
  final String at;

  /// The value.
  final num    value;

  /// Creates a point.
  const JobPoint( { required this.at, required this.value } );

  /// Reads a point; null when the value is not a number.
  static JobPoint? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final value = json[ "value" ];
    if ( value is! num ) return null;
    return JobPoint( at: nonEmptyString( json[ "at" ] ) ?? "", value: value );
  }

  @override
  List<Object?> get props => [ at, value ];
}

List<JobPoint> _points( Object? json ) =>
    json is List ? json.map( JobPoint.fromJson ).whereType<JobPoint>().toList( growable: false ) : const [];

/// The age of a refresh job's output; the server computes the age when it answers.
class JobFreshness extends Equatable {
  /// Hours since the output was built, or null.
  final num? ageHours;

  /// The age in hours past which the output is stale, or null.
  final num? staleAfterHours;

  /// Creates a freshness record.
  const JobFreshness( { this.ageHours, this.staleAfterHours } );

  /// Reads freshness; null for a non-map.
  static JobFreshness? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    return JobFreshness(
      ageHours        : asOrNull<num>( json[ "age_hours" ] ),
      staleAfterHours : asOrNull<num>( json[ "stale_after_hours" ] ),
    );
  }

  @override
  List<Object?> get props => [ ageHours, staleAfterHours ];
}

/// What the job still has to look at; every null figure means not reported.
class JobScanDebt extends Equatable {
  /// How many are left.
  final int?          count;

  /// How many have never been checked.
  final int?          neverChecked;

  /// How many the last run drained.
  final int?          drainedLastRun;

  /// How many arrived since the run before.
  final int?          arrivedLastInterval;

  /// Set for a refresh job, whose debt is the output's age instead of a count.
  final JobFreshness? freshness;

  /// The count over time, oldest first.
  final List<JobPoint> points;

  /// `days`, `never_at_this_rate` or `not_enough_runs`, or null.
  final String?       clearsKind;

  /// Days until clear when [clearsKind] is `days`; the server sends one decimal place.
  final num?          clearsDays;

  /// Creates a scan debt.
  const JobScanDebt( {
    this.count,
    this.neverChecked,
    this.drainedLastRun,
    this.arrivedLastInterval,
    this.freshness,
    this.points = const [],
    this.clearsKind,
    this.clearsDays,
  } );

  /// Reads a scan debt; null for a non-map.
  static JobScanDebt? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final clears = json[ "clears_in" ];
    return JobScanDebt(
      count               : asOrNull<int>( json[ "count" ] ),
      neverChecked        : asOrNull<int>( json[ "never_checked" ] ),
      drainedLastRun      : asOrNull<int>( json[ "drained_last_run" ] ),
      arrivedLastInterval : asOrNull<int>( json[ "arrived_last_interval" ] ),
      freshness           : JobFreshness.fromJson( json[ "freshness" ] ),
      points              : _points( json[ "points" ] ),
      clearsKind          : clears is Map ? nonEmptyString( clears[ "kind" ] ) : null,
      clearsDays          : clears is Map ? asOrNull<num>( clears[ "days" ] ) : null,
    );
  }

  @override
  List<Object?> get props => [
    count, neverChecked, drainedLastRun, arrivedLastInterval, freshness, points, clearsKind, clearsDays,
  ];
}

/// The rows, or named piles, the job leaves for people to act on.
class JobFixDebt extends Equatable {
  /// `rows` for task-store rows, `reported` for piles the job only names.
  final String  kind;

  /// Findings not yet filed as rows.
  final int?    unfiled;

  /// Rows open now.
  final int?    openNow;

  /// Rows closed in the window.
  final int?    closedInWindow;

  /// The named pile's size, for kind `reported`.
  final int?    openReported;

  /// The running total of rows opened, oldest first.
  final List<JobPoint> points;

  /// Creates a fix debt.
  const JobFixDebt( {
    required this.kind,
    this.unfiled,
    this.openNow,
    this.closedInWindow,
    this.openReported,
    this.points = const [],
  } );

  /// Reads a fix debt; null for a non-map.
  static JobFixDebt? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    return JobFixDebt(
      kind           : nonEmptyString( json[ "kind" ] ) ?? "rows",
      unfiled        : asOrNull<int>( json[ "unfiled" ] ),
      openNow        : asOrNull<int>( json[ "open_now" ] ),
      closedInWindow : asOrNull<int>( json[ "closed_in_window" ] ),
      openReported   : asOrNull<int>( json[ "open_reported" ] ),
      points         : _points( json[ "points" ] ),
    );
  }

  @override
  List<Object?> get props => [ kind, unfiled, openNow, closedInWindow, openReported, points ];
}

/// When the job should run, as the server's registry says.
class JobSchedule extends Equatable {
  /// Each schedule entry in words, such as "cron 0 19 * * *".
  final List<String> entries;

  /// When a run was last due, or null.
  final String?      lastDue;

  /// When the next run is due, or null.
  final String?      nextDue;

  /// Minutes a run may be late before the job is silent.
  final int?         graceMinutes;

  /// Seconds of grace; wins over [graceMinutes] when set.
  final int?         graceSeconds;

  /// Creates a schedule.
  const JobSchedule( {
    this.entries = const [],
    this.lastDue,
    this.nextDue,
    this.graceMinutes,
    this.graceSeconds,
  } );

  /// Reads a schedule; null for a non-map.
  static JobSchedule? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    return JobSchedule(
      entries      : stringList( json[ "entries" ] ),
      lastDue      : nonEmptyString( json[ "last_due" ] ),
      nextDue      : nonEmptyString( json[ "next_due" ] ),
      graceMinutes : asOrNull<int>( json[ "grace_minutes" ] ),
      graceSeconds : asOrNull<int>( json[ "grace_seconds" ] ),
    );
  }

  @override
  List<Object?> get props => [ entries, lastDue, nextDue, graceMinutes, graceSeconds ];
}

/// Up or down, for a job that is a running service and not a scheduled run.
class JobLiveness extends Equatable {
  /// The service unit's name.
  final String unit;

  /// True when up, false when down, null when the unit is not loaded.
  final bool?  up;

  /// Creates a liveness record.
  const JobLiveness( { required this.unit, this.up } );

  /// Reads liveness; null for a non-map.
  static JobLiveness? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final up = json[ "up" ];
    return JobLiveness( unit: nonEmptyString( json[ "unit" ] ) ?? "", up: up is bool ? up : null );
  }

  @override
  List<Object?> get props => [ unit, up ];
}

/// A labelled link: a file behind a figure, or a task-store row shown by its title.
class JobLink extends Equatable {
  /// The text shown.
  final String  label;

  /// The file path, or the row id; shown only when there is no [label].
  final String  detail;

  /// A server path to open, or null when the server gives none.
  final String? href;

  /// Creates a link.
  const JobLink( { required this.label, this.detail = "", this.href } );

  /// Reads an evidence entry: `label`, `path` and `href`.
  static JobLink? evidenceFromJson( Object? json ) {
    if ( json is! Map ) return null;
    final label = nonEmptyString( json[ "label" ] );
    final path  = nonEmptyString( json[ "path" ] ) ?? "";
    if ( label == null && path.isEmpty ) return null;
    return JobLink( label: label ?? path, detail: path, href: nonEmptyString( json[ "href" ] ) );
  }

  /// Reads a task row reference: `id`, `title` and `href`.
  static JobLink? rowFromJson( Object? json ) {
    if ( json is! Map ) return null;
    final id    = nonEmptyString( json[ "id" ] ) ?? "";
    final title = nonEmptyString( json[ "title" ] );
    if ( title == null && id.isEmpty ) return null;
    return JobLink( label: title ?? id, detail: id, href: nonEmptyString( json[ "href" ] ) );
  }

  @override
  List<Object?> get props => [ label, detail, href ];
}

List<T> _list<T>( Object? json, T? Function( Object? ) read ) =>
    json is List ? json.map( read ).whereType<T>().toList( growable: false ) : const [];

/// One job, or one target of a job, joined with its switch when it has one.
///
/// Null means not reported. A debt that does not apply is false in [appliesScan] or
/// [appliesFix] and is not shown at all, so the two cases look different.
class JobEntry extends Equatable {
  /// The registry id; the path segment of Run now.
  final String         job;

  /// The target's name, or null for a job itself.
  final String?        target;

  /// The job's title.
  final String         title;

  /// What the job does, in two or three sentences.
  final String         description;

  /// Who owns the job.
  final String         owner;

  /// Who hears its alerts besides the owner.
  final List<String>   audience;

  /// How often an alert may repeat, in seconds, or null.
  final int?           notifyIntervalSeconds;

  /// The server's verdict.
  final JobState       state;

  /// True while a run is in progress.
  final bool           running;

  /// True when the job has neither a schedule nor a liveness unit.
  final bool           unscheduled;

  /// True when the installed schedule could not be read.
  final bool           scheduleUnverified;

  /// Every true rule, worst first.
  final List<JobReason> reasons;

  /// False when scan debt does not apply to this job.
  final bool           appliesScan;

  /// False when fix debt does not apply to this job.
  final bool           appliesFix;

  /// The last attempt, or null.
  final JobAttempt?    lastAttempt;

  /// The start time of the last attempt that finished clean or carried, or null.
  final String?        lastFinishedAt;

  /// How many attempts in a row failed, or null.
  final int?           consecutiveFailures;

  /// How much the last run found, or null.
  final int?           workFoundLastRun;

  /// The last attempts, oldest first, with missed runs as entries.
  final List<JobStripEntry> strip;

  /// Scan debt, or null.
  final JobScanDebt?   scanDebt;

  /// Fix debt, or null.
  final JobFixDebt?    fixDebt;

  /// The schedule, or null.
  final JobSchedule?   schedule;

  /// Liveness for a service job, or null.
  final JobLiveness?   liveness;

  /// Files behind the figures.
  final List<JobLink>  evidence;

  /// Task-store rows the job points at.
  final List<JobLink>  rows;

  /// True when the job has a command Run now can start.
  final bool           runnable;

  /// Why the state is unknown, or null.
  final String?        unknownReason;

  /// The job's targets, each its own entry with no switch.
  final List<JobEntry> targets;

  /// The job's switch row, or null when the switch list lacks it.
  final CronJob?       cron;

  /// True for a switch whose job the summary does not report on.
  final bool           cronOnly;

  /// Creates an entry.
  const JobEntry( {
    required this.job,
    required this.title,
    this.target,
    this.description = "",
    this.owner = "",
    this.audience = const [],
    this.notifyIntervalSeconds,
    this.state = JobState.unknown,
    this.running = false,
    this.unscheduled = false,
    this.scheduleUnverified = false,
    this.reasons = const [],
    this.appliesScan = false,
    this.appliesFix = false,
    this.lastAttempt,
    this.lastFinishedAt,
    this.consecutiveFailures,
    this.workFoundLastRun,
    this.strip = const [],
    this.scanDebt,
    this.fixDebt,
    this.schedule,
    this.liveness,
    this.evidence = const [],
    this.rows = const [],
    this.runnable = false,
    this.unknownReason,
    this.targets = const [],
    this.cron,
    this.cronOnly = false,
  } );

  /// Reads one summary entry and its targets.
  ///
  /// Ensures:
  ///   - returns null when the body is not a map with a non-empty `job`
  ///   - a missing title falls back to the job id; a missing state is unknown
  ///   - the booleans are true only for a JSON `true`
  static JobEntry? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final job = nonEmptyString( json[ "job" ] );
    if ( job == null ) return null;
    final applies  = json[ "applies" ];
    final finished = json[ "last_finished" ];
    return JobEntry(
      job                   : job,
      target                : nonEmptyString( json[ "target" ] ),
      title                 : nonEmptyString( json[ "title" ] ) ?? job,
      description           : nonEmptyString( json[ "description" ] ) ?? "",
      owner                 : nonEmptyString( json[ "owner" ] ) ?? "",
      audience              : stringList( json[ "audience" ] ),
      notifyIntervalSeconds : asOrNull<int>( json[ "notify_interval_seconds" ] ),
      state                 : JobState.parse( json[ "state" ] ),
      running               : json[ "running" ] == true,
      unscheduled           : json[ "unscheduled" ] == true,
      scheduleUnverified    : json[ "schedule_unverified" ] == true,
      reasons               : _list( json[ "reasons" ], JobReason.fromJson ),
      appliesScan           : applies is Map && applies[ "scan_debt" ] == true,
      appliesFix            : applies is Map && applies[ "fix_debt" ] == true,
      lastAttempt           : JobAttempt.fromJson( json[ "last_attempt" ] ),
      lastFinishedAt        : finished is Map ? nonEmptyString( finished[ "started_at" ] ) : null,
      consecutiveFailures   : asOrNull<int>( json[ "consecutive_failures" ] ),
      workFoundLastRun      : asOrNull<int>( json[ "work_found_last_run" ] ),
      strip                 : _list( json[ "strip" ], JobStripEntry.fromJson ),
      scanDebt              : JobScanDebt.fromJson( json[ "scan_debt" ] ),
      fixDebt               : JobFixDebt.fromJson( json[ "fix_debt" ] ),
      schedule              : JobSchedule.fromJson( json[ "schedule" ] ),
      liveness              : JobLiveness.fromJson( json[ "liveness" ] ),
      evidence              : _list( json[ "evidence" ], JobLink.evidenceFromJson ),
      rows                  : _list( json[ "rows" ], JobLink.rowFromJson ),
      runnable              : json[ "runnable" ] == true,
      unknownReason         : nonEmptyString( json[ "unknown_reason" ] ),
      targets               : _list( json[ "targets" ], JobEntry.fromJson ),
    );
  }

  /// The entry for a switch the summary does not report on.
  ///
  /// Ensures:
  ///   - state unknown, no figures, nothing runnable, [cronOnly] true, and [row] attached
  factory JobEntry.cronOnlyFrom( CronJob row ) => JobEntry(
    job         : row.job,
    title       : row.title,
    description : row.description,
    cron        : row,
    cronOnly    : true,
  );

  /// A stable key for this job or target, used to remember which tiles are open.
  String get key => target == null ? job : "$job/$target";

  /// This entry with its switch row replaced.
  JobEntry withCron( CronJob? row ) => JobEntry(
    job                   : job,
    target                : target,
    title                 : title,
    description           : description,
    owner                 : owner,
    audience              : audience,
    notifyIntervalSeconds : notifyIntervalSeconds,
    state                 : state,
    running               : running,
    unscheduled           : unscheduled,
    scheduleUnverified    : scheduleUnverified,
    reasons               : reasons,
    appliesScan           : appliesScan,
    appliesFix            : appliesFix,
    lastAttempt           : lastAttempt,
    lastFinishedAt        : lastFinishedAt,
    consecutiveFailures   : consecutiveFailures,
    workFoundLastRun      : workFoundLastRun,
    strip                 : strip,
    scanDebt              : scanDebt,
    fixDebt               : fixDebt,
    schedule              : schedule,
    liveness              : liveness,
    evidence              : evidence,
    rows                  : rows,
    runnable              : runnable,
    unknownReason         : unknownReason,
    targets               : targets,
    cron                  : row,
    cronOnly              : cronOnly,
  );

  @override
  List<Object?> get props => [
    job, target, title, description, owner, audience, notifyIntervalSeconds, state, running,
    unscheduled, scheduleUnverified, reasons, appliesScan, appliesFix, lastAttempt,
    lastFinishedAt, consecutiveFailures, workFoundLastRun, strip, scanDebt, fixDebt, schedule,
    liveness, evidence, rows, runnable, unknownReason, targets, cron, cronOnly,
  ];
}

/// The `GET /api/jobs/summary` body: every reported job and what this login may do.
class JobsSummary extends Equatable {
  /// One entry per reported job, in the server's order.
  final List<JobEntry> jobs;

  /// True only for the operator's login, the one login Run now accepts.
  final bool           callerIsOperator;

  /// When the server built the answer; the pane prints times relative to its day.
  final String         generatedAt;

  /// How many registered jobs have reporting switched off, or null.
  final int?           reportingOff;

  /// Creates a summary.
  const JobsSummary( {
    this.jobs = const [],
    this.callerIsOperator = false,
    this.generatedAt = "",
    this.reportingOff,
  } );

  /// Reads the body; entries without a job id are skipped.
  factory JobsSummary.fromJson( Object? json ) {
    final map = json is Map ? json : const <String, Object?>{};
    return JobsSummary(
      jobs             : _list( map[ "jobs" ], JobEntry.fromJson ),
      callerIsOperator : map[ "caller_is_operator" ] == true,
      generatedAt      : nonEmptyString( map[ "generated_at" ] ) ?? "",
      reportingOff     : asOrNull<int>( map[ "reporting_off" ] ),
    );
  }

  @override
  List<Object?> get props => [ jobs, callerIsOperator, generatedAt, reportingOff ];
}

/// Joins the summary's jobs with the switch rows by job id.
///
/// Ensures:
///   - one entry per summary job, in the summary's order, each carrying its switch row or null
///   - then one [JobEntry.cronOnlyFrom] entry per switch row no summary job names, in switch order
///   - targets stay nested under their job and carry no switch
List<JobEntry> mergeJobs( List<JobEntry> jobs, List<CronJob> cronRows ) {
  final byJob = { for ( final row in cronRows ) row.job: row };
  final named = { for ( final j in jobs ) j.job };
  return [
    for ( final j in jobs ) j.withCron( byJob[ j.job ] ),
    for ( final row in cronRows ) if ( !named.contains( row.job ) ) JobEntry.cronOnlyFrom( row ),
  ];
}

/// Everything the Background Jobs pane shows from one read of both endpoints.
class BackgroundJobsSnapshot extends Equatable {
  /// The merged list, in [mergeJobs] order.
  final List<JobEntry> jobs;

  /// Every switch row, so a job inside another job's tick can say its host is off.
  final List<CronJob>  cronRows;

  /// True only for the operator's login.
  final bool           callerIsOperator;

  /// True only for an administrator login, the one that may flip switches.
  final bool           callerIsAdmin;

  /// The summary's `generated_at`, or empty when the summary failed.
  final String         generatedAt;

  /// How many jobs have reporting switched off, or null.
  final int?           reportingOff;

  /// One sentence per endpoint that failed; the rows from the other still show.
  final List<String>   problems;

  /// Creates a snapshot.
  const BackgroundJobsSnapshot( {
    this.jobs = const [],
    this.cronRows = const [],
    this.callerIsOperator = false,
    this.callerIsAdmin = false,
    this.generatedAt = "",
    this.reportingOff,
    this.problems = const [],
  } );

  /// This snapshot with each row of [rows] swapped in by job id, in the list and the jobs.
  ///
  /// Ensures:
  ///   - a job the switch list lacks is ignored
  BackgroundJobsSnapshot withCronRows( Iterable<CronJob> rows ) {
    final byId = { for ( final row in rows ) row.job: row };
    if ( byId.isEmpty ) return this;
    return BackgroundJobsSnapshot(
      jobs             : [
        for ( final j in jobs ) byId.containsKey( j.job ) && j.cron != null ? j.withCron( byId[ j.job ] ) : j,
      ],
      cronRows         : [ for ( final r in cronRows ) byId[ r.job ] ?? r ],
      callerIsOperator : callerIsOperator,
      callerIsAdmin    : callerIsAdmin,
      generatedAt      : generatedAt,
      reportingOff     : reportingOff,
      problems         : problems,
    );
  }

  @override
  List<Object?> get props => [
    jobs, cronRows, callerIsOperator, callerIsAdmin, generatedAt, reportingOff, problems,
  ];
}

/// What a Run now request came back with: a start, or the server's refusal.
class JobRunResult extends Equatable {
  /// True when the server started the run or passed it to the host.
  final bool   started;

  /// The sentence the tile shows.
  final String message;

  /// Creates a result.
  const JobRunResult( { required this.started, required this.message } );

  @override
  List<Object?> get props => [ started, message ];
}
