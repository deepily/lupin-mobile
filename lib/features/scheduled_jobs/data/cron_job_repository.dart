import 'package:dio/dio.dart';

import '../../fleet_status/data/fleet_repository.dart';
import 'cron_job_models.dart';

/// Reads the scheduled jobs and flips one job's switch.
///
/// The shared Dio's auth interceptor adds the Bearer token and retries once on a 401. That
/// is why both calls leave `validateStatus` at its default. Failures are
/// [FleetApiException], the app's server-refusal type for the fleet's controls.
class CronJobRepository {
  /// The list path; a flip goes to `<path>/<job>/enabled`.
  static const String cronJobsEndpoint = "/api/cron-jobs";

  final Dio _dio;

  /// Creates the repository over the shared Dio.
  const CronJobRepository( this._dio );

  /// Fetches every job row and whether this login is an administrator.
  ///
  /// Ensures:
  ///     - raises [FleetApiException] on a refusal or transport failure
  ///     - a cancelled request rethrows the DioException unflattened
  Future<CronJobList> fetchJobs( { CancelToken? cancelToken } ) async {
    try {
      final res = await _dio.get<Object?>( cronJobsEndpoint, cancelToken: cancelToken );
      return CronJobList.fromJson( res.data );
    } on DioException catch ( e ) {
      if ( e.type == DioExceptionType.cancel ) rethrow;
      throw _refusal( e, "Scheduled jobs unavailable" );
    }
  }

  /// Turns one job on or off and returns the row the server read back.
  ///
  /// Only an administrator login may flip a switch; the server answers everyone else 403.
  ///
  /// Ensures:
  ///     - one PUT of `{"on": <on>}` per call
  ///     - returns null when a 2xx body holds no usable row, so the caller re-reads
  ///     - raises [FleetApiException] carrying the server's `detail` sentence otherwise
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
    return FleetApiException(
      FleetRepository.detailFrom( response!.data, status ), statusCode: status );
  }
}
