import 'package:equatable/equatable.dart';

import '../../../core/utils/json_fields.dart';

/// One scheduled job and its on/off switch, as `GET /api/cron-jobs` reports it.
class CronJob extends Equatable {
  /// The registry id, also the path segment of the flip request.
  final String  job;

  /// The job's title.
  final String  title;

  /// What the job does.
  final String  description;

  /// The schedule in words.
  final String  schedule;

  /// The switch, or null when the configuration file does not say.
  final bool?   enabled;

  /// False when the job does not read its switch, so a flip would change nothing.
  final bool    honoured;

  /// True when the file was edited by hand since the last recorded flip.
  final bool    drift;

  /// Who last flipped the switch, or null when unknown.
  final String? lastChangedBy;

  /// When it was last flipped, as the server's ISO-8601 text, or null.
  final String? lastChangedAt;

  /// "run" or "tick" for when the job reads its switch, or null.
  final String? reads;

  /// True for a job whose being off silences what would report it.
  final bool    alarm;

  /// The job whose tick this one runs inside, or null.
  final String? inside;

  /// Creates a job row.
  const CronJob( {
    required this.job,
    required this.title,
    this.description = "",
    this.schedule = "",
    this.enabled,
    this.honoured = false,
    this.drift = false,
    this.lastChangedBy,
    this.lastChangedAt,
    this.reads,
    this.alarm = false,
    this.inside,
  } );

  /// Reads one row, from the list, a flip's answer or a change event.
  ///
  /// Ensures:
  ///     - returns null when the body is not a map with a non-empty `job`
  ///     - `enabled` is null unless the server sent a JSON boolean
  ///     - `honoured`, `drift` and `alarm` are true only for a JSON `true`
  ///     - a missing title falls back to the job id
  static CronJob? fromJson( Object? json ) {
    if ( json is! Map ) return null;
    final job = nonEmptyString( json[ "job" ] );
    if ( job == null ) return null;
    final enabled = json[ "enabled" ];
    return CronJob(
      job           : job,
      title         : nonEmptyString( json[ "title" ] ) ?? job,
      description   : nonEmptyString( json[ "description" ] ) ?? "",
      schedule      : nonEmptyString( json[ "schedule" ] ) ?? "",
      enabled       : enabled is bool ? enabled : null,
      honoured      : json[ "honoured" ] == true,
      drift         : json[ "drift" ] == true,
      lastChangedBy : nonEmptyString( json[ "last_changed_by" ] ),
      lastChangedAt : nonEmptyString( json[ "last_changed_at" ] ),
      reads         : nonEmptyString( json[ "reads" ] ),
      alarm         : json[ "alarm" ] == true,
      inside        : nonEmptyString( json[ "inside" ] ),
    );
  }


  @override
  List<Object?> get props => [
    job, title, description, schedule, enabled, honoured, drift, lastChangedBy,
    lastChangedAt, reads, alarm, inside,
  ];
}

/// Every scheduled job, with whether this login may flip the switches.
class CronJobList extends Equatable {
  /// One row per registry job, in registry order.
  final List<CronJob> jobs;

  /// True only for an administrator login, as the server judged it.
  final bool          callerIsAdmin;

  /// Creates a list.
  const CronJobList( { this.jobs = const [], this.callerIsAdmin = false } );

  /// Reads the `GET /api/cron-jobs` body.
  ///
  /// Ensures:
  ///     - rows without a job id are skipped
  ///     - `callerIsAdmin` is true only when the server sent a JSON `true`
  factory CronJobList.fromJson( Object? json ) {
    final map  = json is Map ? json : const <String, Object?>{};
    final rows = map[ "jobs" ];
    return CronJobList(
      jobs          : rows is List
          ? rows.map( CronJob.fromJson ).whereType<CronJob>().toList( growable: false )
          : const [],
      callerIsAdmin : map[ "caller_is_admin" ] == true,
    );
  }

  /// Swaps in each row of [rows] by job id; a job the list lacks is ignored.
  CronJobList withRows( Iterable<CronJob> rows ) {
    final byId = { for ( final row in rows ) row.job: row };
    return CronJobList(
      jobs          : [ for ( final j in jobs ) byId[ j.job ] ?? j ],
      callerIsAdmin : callerIsAdmin,
    );
  }

  /// True when [job] runs inside another job's tick and that job is off.
  bool isOffWithHost( CronJob job ) =>
      job.inside != null && jobs.any( ( h ) => h.job == job.inside && h.enabled == false );

  @override
  List<Object?> get props => [ jobs, callerIsAdmin ];
}
