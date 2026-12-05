// BackgroundJobsRepository over a stubbed Dio, fed the captured fixtures.

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/features/background_jobs/data/background_jobs_repository.dart';
import 'package:lupin_mobile/features/fleet_status/data/fleet_repository.dart';

import '../../_helpers/fixture_loader.dart';
import '../_helpers/stub_dio.dart';

const String kSummary = "GET /api/jobs/summary";
const String kCron    = "GET /api/cron-jobs";

void main() {
  late StubAdapter adapter;
  late BackgroundJobsRepository repo;

  setUp( () {
    adapter = StubAdapter();
    repo    = BackgroundJobsRepository( makeDio( adapter ) );
  } );

  group( "fetch", () {
    test( "both endpoints: the joined list and both caller flags", () async {
      adapter.handlers[ kSummary ] = ( _ ) => jsonBodyFromFixture( "background_jobs/jobs_summary.json" );
      adapter.handlers[ kCron ]    = ( _ ) => jsonBodyFromFixture( "background_jobs/cron_jobs.json" );
      final shot = await repo.fetch();
      final shape = loadFixture( "background_jobs/shape.json" );
      expect( shot.jobs.length, ( shape[ "jobs" ] as int ) + ( shape[ "cron_only" ] as List ).length );
      expect( shot.cronRows.length, shape[ "cron_rows" ] );
      expect( shot.callerIsOperator, shape[ "caller_is_operator" ] );
      expect( shot.callerIsAdmin, shape[ "caller_is_admin" ] );
      expect( shot.problems, isEmpty );
      expect( shot.generatedAt, startsWith( "2026-" ) );
    } );

    test( "summary fails: the switches still show, with one problem line", () async {
      adapter.handlers[ kSummary ] = ( _ ) => jsonBody( { "detail": "job registry unusable" }, status: 500 );
      adapter.handlers[ kCron ]    = ( _ ) => jsonBodyFromFixture( "background_jobs/cron_jobs.json" );
      final shot = await repo.fetch();
      expect( shot.jobs, isNotEmpty );
      expect( shot.jobs.every( ( j ) => j.cronOnly ), isTrue );
      expect( shot.problems, [ "Could not load the job reports: job registry unusable" ] );
    } );

    test( "switches fail: the reports still show, with one problem line", () async {
      adapter.handlers[ kSummary ] = ( _ ) => jsonBodyFromFixture( "background_jobs/jobs_summary.json" );
      adapter.handlers[ kCron ]    = ( _ ) => jsonBody( { "detail": "nope" }, status: 503 );
      final shot = await repo.fetch();
      expect( shot.jobs.every( ( j ) => j.cron == null ), isTrue );
      expect( shot.callerIsAdmin, isFalse );
      expect( shot.problems, [ "Could not load the scheduled jobs: nope" ] );
    } );

    test( "both fail: a FleetApiException carrying the summary's sentence", () async {
      adapter.handlers[ kSummary ] = ( _ ) => jsonBody( { "detail": "down" }, status: 502 );
      adapter.handlers[ kCron ]    = ( _ ) => jsonBody( { "detail": "down too" }, status: 502 );
      await expectLater( repo.fetch(), throwsA( isA<FleetApiException>()
          .having( ( e ) => e.message, "message", "Background jobs unavailable: down" )
          .having( ( e ) => e.statusCode, "status", 502 ) ) );
    } );

    test( "a cancelled read rethrows the DioException", () async {
      final token = CancelToken()..cancel();
      adapter.handlers[ kSummary ] = ( _ ) => jsonBody( {} );
      adapter.handlers[ kCron ]    = ( _ ) => jsonBody( {} );
      await expectLater( repo.fetch( cancelToken: token ), throwsA( isA<DioException>() ) );
    } );
  } );

  group( "runNow", () {
    test( "started and sent to host", () async {
      adapter.handlers[ "POST /api/jobs/disk-report/run" ] =
          ( _ ) => jsonBody( { "job": "disk-report", "status": "started", "trigger": "hand" } );
      expect( ( await repo.runNow( "disk-report" ) ).message, "Started" );
      adapter.handlers[ "POST /api/jobs/disk-report/run" ] =
          ( _ ) => jsonBody( { "job": "disk-report", "status": "sent_to_host" } );
      final sent = await repo.runNow( "disk-report", target: "lupin-mobile" );
      expect( sent.started, isTrue );
      expect( sent.message, "Sent to the host" );
      expect( adapter.captured.last.queryParameters, { "target": "lupin-mobile" } );
    } );

    test( "the captured 403 for a login that is not the operator", () async {
      final captured = loadFixture( "background_jobs/run_not_operator.json" );
      adapter.handlers[ "POST /api/jobs/x/run" ] =
          ( _ ) => jsonBody( captured[ "body" ], status: captured[ "status_code" ] as int );
      final result = await repo.runNow( "x" );
      expect( result.started, isFalse );
      expect( result.message, ( captured[ "body" ] as Map )[ "detail" ] );
    } );

    test( "each refusal reason in words", () {
      String said( int status, Map<String, Object?> body ) =>
          BackgroundJobsRepository.runResultFrom( status, body ).message;
      expect( said( 409, { "status": "refused", "reason": "lock_held" } ), "Not started: a run is already going" );
      expect( said( 422, { "status": "refused", "reason": "not_runnable" } ), "Not started: this job has no command to run" );
      expect( said( 404, { "status": "refused", "reason": "unknown_job" } ), "Not started: the server does not know this job" );
      expect( said( 422, { "status": "refused", "reason": "launch_failed" } ), "Not started: the server could not launch it" );
      expect( said( 422, { "status": "refused", "reason": "launch_failed", "detail": "Not started: no script." } ),
          "Not started: no script." );
      expect( said( 500, {} ), "Not started (HTTP 500)" );
      expect( said( 403, {} ), "Run now is for the operator only." );
    } );

    test( "a transport failure raises", () async {
      adapter.handlers[ "POST /api/jobs/x/run" ] = ( _ ) => throw DioException( requestOptions: RequestOptions() );
      await expectLater( repo.runNow( "x" ), throwsA( isA<FleetApiException>() ) );
    } );
  } );

  group( "setEnabled", () {
    test( "returns the row the server read back", () async {
      adapter.handlers[ "PUT /api/cron-jobs/pokes/enabled" ] =
          ( _ ) => jsonBody( { "job": "pokes", "title": "Pokes", "enabled": false } );
      final row = await repo.setEnabled( "pokes", false );
      expect( row!.enabled, isFalse );
      expect( adapter.captured.last.data, { "on": false } );
    } );

    test( "a 403 raises with the server's sentence", () async {
      adapter.handlers[ "PUT /api/cron-jobs/pokes/enabled" ] =
          ( _ ) => jsonBody( { "detail": "Admins only." }, status: 403 );
      await expectLater( repo.setEnabled( "pokes", true ), throwsA( isA<FleetApiException>()
          .having( ( e ) => e.message, "message", "Admins only." ) ) );
    } );

    test( "a transport failure raises with the fallback", () async {
      adapter.handlers[ "PUT /api/cron-jobs/pokes/enabled" ] =
          ( _ ) => throw DioException( requestOptions: RequestOptions(), message: "offline" );
      await expectLater( repo.setEnabled( "pokes", true ), throwsA( isA<FleetApiException>()
          .having( ( e ) => e.message, "message", "Switch not saved: offline" ) ) );
    } );
  } );
}
