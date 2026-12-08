import 'package:dio/dio.dart';

import '../../fleet_status/data/fleet_repository.dart';
import 'cron_job_models.dart';
import 'job_models.dart';

/// Reads both job endpoints and joins them, starts a run, and flips a switch.
///
/// The shared Dio's auth interceptor adds the Bearer token and retries once on a 401.
/// Failures are [FleetApiException], the app's server-refusal type for fleet controls.
class BackgroundJobsRepository {
  /// How each job is doing.
  static const String summaryEndpoint = "/api/jobs/summary";

  /// Each job's switch; a flip goes to `<path>/<job>/enabled`.
  static const String cronJobsEndpoint = "/api/cron-jobs";

  final Dio _dio;

  /// Creates the repository over the shared Dio.
  const BackgroundJobsRepository( this._dio );

  /// Reads both endpoints in parallel and returns one joined list.
  ///
  /// Ensures:
  ///   - when one endpoint fails, returns what the other gave, with one problem sentence
  ///   - raises [FleetApiException] only when both fail
  ///   - a cancelled request rethrows the DioException unflattened
  Future<BackgroundJobsSnapshot> fetch( { CancelToken? cancelToken } ) async {
    final results = await Future.wait( [
      _read( summaryEndpoint, cancelToken ),
      _read( cronJobsEndpoint, cancelToken ),
    ] );
    final ( summaryBody, summaryError ) = results[ 0 ];
    final ( cronBody, cronError )       = results[ 1 ];
    if ( summaryError != null && cronError != null ) {
      throw FleetApiException( "Background jobs unavailable: ${ summaryError.message }",
          statusCode: summaryError.statusCode );
    }
    final summary = summaryError == null ? JobsSummary.fromJson( summaryBody ) : const JobsSummary();
    final cron    = cronError == null ? CronJobList.fromJson( cronBody ) : const CronJobList();
    return BackgroundJobsSnapshot(
      jobs             : mergeJobs( summary.jobs, cron.jobs ),
      cronRows         : cron.jobs,
      callerIsOperator : summary.callerIsOperator,
      callerIsAdmin    : cron.callerIsAdmin,
      generatedAt      : summary.generatedAt,
      reportingOff     : summary.reportingOff,
      problems         : [
        if ( summaryError != null ) "Could not load the job reports: ${ summaryError.message }",
        if ( cronError != null ) "Could not load the scheduled jobs: ${ cronError.message }",
      ],
    );
  }

  Future<( Object?, FleetApiException? )> _read( String path, CancelToken? token ) async {
    try {
      final res = await _dio.get<Object?>( path, cancelToken: token );
      return ( res.data, null );
    } on DioException catch ( e ) {
      if ( e.type == DioExceptionType.cancel ) rethrow;
      return ( null, _refusal( e, "HTTP error" ) );
    }
  }

  /// Asks the server to start one run of [job], or of one [target] of it, now.
  ///
  /// The server accepts only the operator's login, and refuses a held lock or a job
  /// with no command. Each refusal comes back as a result, not an exception.
  ///
  /// Ensures:
  ///   - a 2xx gives a started result naming "started" or "sent to host"
  ///   - a refusal with a body gives its reason and detail as the message
  ///   - raises [FleetApiException] only for a transport failure
  Future<JobRunResult> runNow( String job, { String? target } ) async {
    try {
      final res = await _dio.post<Object?>(
        "/api/jobs/${ Uri.encodeComponent( job ) }/run",
        queryParameters : target == null ? null : <String, Object?>{ "target": target },
      );
      return runResultFrom( res.statusCode ?? 200, res.data );
    } on DioException catch ( e ) {
      final response = e.response;
      if ( response?.statusCode == null ) {
        throw FleetApiException( "Run now failed: ${ e.message ?? e.type.name }" );
      }
      return runResultFrom( response!.statusCode!, response.data );
    }
  }

  /// Reads a Run now answer into the sentence the tile shows.
  ///
  /// Ensures:
  ///   - 2xx: "Started" or "Sent to the host"
  ///   - 403: the server's detail, or "Run now is for the operator only."
  ///   - the server's detail alone when it sends one, as the desktop pane shows it
  ///   - otherwise the refusal reason (lock_held, not_runnable, unknown_job, launch_failed)
  ///     in words
  static JobRunResult runResultFrom( int status, Object? body ) {
    final map = body is Map ? body : const <String, Object?>{};
    if ( status >= 200 && status < 300 ) {
      final sent = map[ "status" ] == "sent_to_host";
      return JobRunResult( started: true, message: sent ? "Sent to the host" : "Started" );
    }
    final detail = map[ "detail" ] is String ? map[ "detail" ] as String : null;
    if ( status == 403 ) {
      return JobRunResult( started: false, message: detail ?? "Run now is for the operator only." );
    }
    final reason = switch ( map[ "reason" ] ) {
      "lock_held"     => "Not started: a run is already going",
      "not_runnable"  => "Not started: this job has no command to run",
      "unknown_job"   => "Not started: the server does not know this job",
      "launch_failed" => "Not started: the server could not launch it",
      _               => "Not started (HTTP $status)",
    };
    return JobRunResult( started: false, message: detail ?? reason );
  }

  /// Turns one job on or off and returns the row the server read back.
  ///
  /// Only an administrator login may flip a switch; the server answers everyone else 403.
  ///
  /// Ensures:
  ///   - one PUT of `{"on": <on>}` per call
  ///   - returns null when a 2xx body holds no usable row, so the caller re-reads
  ///   - raises [FleetApiException] carrying the server's `detail` sentence otherwise
  Future<CronJob?> setEnabled( String job, bool on ) async {
    try {
      final res = await _dio.put<Object?>(
        "$cronJobsEndpoint/${ Uri.encodeComponent( job ) }/enabled",
        data : <String, Object?>{ "on": on },
      );
      return CronJob.fromJson( res.data );
    } on DioException catch ( e ) {
      throw _refusal( e, "Switch not saved" );
    }
  }

  FleetApiException _refusal( DioException e, String fallback ) {
    final response = e.response;
    final status   = response?.statusCode;
    if ( status == null ) return FleetApiException( "$fallback: ${ e.message ?? e.type.name }" );
    return FleetApiException( FleetRepository.detailFrom( response!.data, status ), statusCode: status );
  }
}
