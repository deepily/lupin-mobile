// BackgroundJobsBloc over a stubbed Dio fed the captured fixtures.

import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/core/constants/app_constants.dart';
import 'package:lupin_mobile/features/background_jobs/data/background_jobs_repository.dart';
import 'package:lupin_mobile/features/background_jobs/domain/background_jobs_bloc.dart';
import 'package:lupin_mobile/features/fleet_status/data/fleet_repository.dart';

import '../../_helpers/fixture_loader.dart';
import '../_helpers/drain_event_loop.dart';
import '../_helpers/stub_dio.dart';

const String kSummary = "GET /api/jobs/summary";
const String kCron    = "GET /api/cron-jobs";
const String kJob     = "duplicate-check-lupin";

void main() {
  late StubAdapter adapter;
  late StreamController<dynamic> frames;
  late BackgroundJobsBloc bloc;

  void serveFixtures() {
    adapter.handlers[ kSummary ] = ( _ ) => jsonBodyFromFixture( "background_jobs/jobs_summary.json" );
    adapter.handlers[ kCron ]    = ( _ ) => jsonBodyFromFixture( "background_jobs/cron_jobs.json" );
  }

  Future<void> settle() => drainEventLoop();

  setUp( () {
    adapter = StubAdapter();
    frames  = StreamController<dynamic>.broadcast();
    bloc    = BackgroundJobsBloc( BackgroundJobsRepository( makeDio( adapter ) ), frames: frames.stream );
  } );

  tearDown( () async {
    await bloc.close();
    await frames.close();
  } );

  test( "load: the joined snapshot lands", () async {
    serveFixtures();
    await bloc.pollOnce( CancelToken() );
    await settle();
    expect( bloc.state.snapshot!.jobs, isNotEmpty );
    expect( bloc.state.error, isNull );
  } );

  test( "both endpoints fail: the error shows and no snapshot appears", () async {
    adapter.handlers[ kSummary ] = ( _ ) => jsonBody( { "detail": "down" }, status: 502 );
    adapter.handlers[ kCron ]    = ( _ ) => jsonBody( { "detail": "down" }, status: 502 );
    await bloc.pollOnce( CancelToken() );
    await settle();
    expect( bloc.state.snapshot, isNull );
    expect( bloc.state.error, "Background jobs unavailable: down" );
  } );

  test( "a later failure keeps the rows already on screen", () async {
    serveFixtures();
    await bloc.pollOnce( CancelToken() );
    await settle();
    final before = bloc.state.snapshot;
    adapter.handlers[ kSummary ] = ( _ ) => jsonBody( { "detail": "down" }, status: 502 );
    adapter.handlers[ kCron ]    = ( _ ) => jsonBody( { "detail": "down" }, status: 502 );
    bloc.add( const BackgroundJobsRefreshRequested() );
    await settle();
    expect( bloc.state.snapshot, before );
    expect( bloc.state.error, isNotNull );
  } );

  test( "one endpoint fails: a snapshot with a problem line, not an error", () async {
    adapter.handlers[ kSummary ] = ( _ ) => jsonBodyFromFixture( "background_jobs/jobs_summary.json" );
    adapter.handlers[ kCron ]    = ( _ ) => jsonBody( { "detail": "nope" }, status: 503 );
    await bloc.pollOnce( CancelToken() );
    await settle();
    expect( bloc.state.error, isNull );
    expect( bloc.state.snapshot!.problems, [ "Could not load the scheduled jobs: nope" ] );
  } );

  test( "a cancelled poll adds nothing", () async {
    serveFixtures();
    await bloc.pollOnce( CancelToken()..cancel() );
    await settle();
    expect( bloc.state, const BackgroundJobsState() );
  } );

  test( "a poll tick re-reads both endpoints", () async {
    serveFixtures();
    await bloc.pollOnce( CancelToken() );
    await bloc.pollOnce( CancelToken() );
    expect( adapter.captured.where( ( o ) => o.path == "/api/jobs/summary" ).length, 2 );
    expect( adapter.captured.where( ( o ) => o.path == "/api/cron-jobs" ).length, 2 );
  } );

  test( "cron_job_switch_changed swaps that one switch in place", () async {
    serveFixtures();
    await bloc.pollOnce( CancelToken() );
    await settle();
    final beforeAll = bloc.state.snapshot!;
    final before    = beforeAll.jobs.firstWhere( ( j ) => j.job == kJob );
    expect( before.cron!.enabled, isTrue );
    frames.add( { "type": AppConstants.eventCronJobSwitchChanged, "job": kJob, "title": "Duplicate check (Lupin)", "enabled": false } );
    frames.add( { "type": "something_else", "job": kJob } );
    frames.add( "not a map" );
    await settle();
    final after = bloc.state.snapshot!;
    expect( after.jobs.firstWhere( ( j ) => j.job == kJob ).cron!.enabled, isFalse );
    expect( after.jobs.where( ( j ) => j.job != kJob ), beforeAll.jobs.where( ( j ) => j.job != kJob ) );
  } );

  test( "a switch event before the first read is dropped", () async {
    frames.add( { "type": AppConstants.eventCronJobSwitchChanged, "job": kJob, "enabled": false } );
    await settle();
    expect( bloc.state.snapshot, isNull );
  } );

  test( "a switch change during a read is laid over the read's older copy", () async {
    adapter.handlers[ kCron ] = ( _ ) => jsonBodyFromFixture( "background_jobs/cron_jobs.json" );
    adapter.handlers[ kSummary ] = ( _ ) => jsonBodyFromFixture( "background_jobs/jobs_summary.json" );
    final read = bloc.pollOnce( CancelToken() );
    frames.add( { "type": AppConstants.eventCronJobSwitchChanged, "job": kJob, "title": "D", "enabled": false } );
    await read;
    await settle();
    expect( bloc.state.snapshot!.jobs.firstWhere( ( j ) => j.job == kJob ).cron!.enabled, isFalse );
  } );

  test( "an older read that lands after a newer one is dropped", () async {
    final gated = _GatedAdapter();
    final slow  = BackgroundJobsBloc( BackgroundJobsRepository( makeDio( gated ) ) );
    addTearDown( slow.close );
    gated.handlers[ kCron ] = ( _ ) => jsonBody( { "jobs": [], "caller_is_admin": false } );
    gated.handlers[ kSummary ] = ( _ ) => jsonBody( { "generated_at": "new", "jobs": [] } );
    final older = slow.pollOnce( CancelToken() );      // its summary waits on the gate
    await settle();
    gated.gate = null;
    await slow.pollOnce( CancelToken() );               // the newer read lands first
    await settle();
    expect( slow.state.snapshot!.generatedAt, "new" );
    gated.release( jsonBody( { "generated_at": "old", "jobs": [] } ) );
    await older;
    await settle();
    expect( slow.state.snapshot!.generatedAt, "new" );
  } );

  test( "an older read that fails after a newer one landed adds no error", () async {
    final gated = _GatedAdapter();
    final slow  = BackgroundJobsBloc( BackgroundJobsRepository( makeDio( gated ) ) );
    addTearDown( slow.close );
    gated.handlers[ kCron ]    = ( _ ) => jsonBody( { "detail": "down" }, status: 503 );
    gated.handlers[ kSummary ] = ( _ ) => jsonBody( { "generated_at": "new", "jobs": [] } );
    final older = slow.pollOnce( CancelToken() );      // its switches fail now, its summary waits
    await settle();
    gated.gate = null;
    gated.handlers[ kCron ] = ( _ ) => jsonBody( { "jobs": [], "caller_is_admin": false } );
    await slow.pollOnce( CancelToken() );               // the newer read lands first
    await settle();
    gated.release( jsonBody( { "detail": "down too" }, status: 503 ) );
    await older;
    await settle();
    expect( slow.state.snapshot!.generatedAt, "new" );
    expect( slow.state.error, isNull );
  } );

  group( "run now", () {
    test( "started: returns the sentence and re-reads", () async {
      serveFixtures();
      adapter.handlers[ "POST /api/jobs/$kJob/run" ] = ( _ ) => jsonBody( { "status": "started" } );
      final result = await bloc.runNow( kJob );
      expect( result.started, isTrue );
      expect( result.message, "Started" );
      expect( adapter.captured.where( ( o ) => o.path == "/api/jobs/summary" ), hasLength( 1 ) );
    } );

    test( "each refusal comes back as a result and does not re-read", () async {
      for ( final ( status, reason ) in [ ( 409, "lock_held" ), ( 422, "not_runnable" ), ( 404, "unknown_job" ),
          ( 422, "launch_failed" ) ] ) {
        adapter.handlers[ "POST /api/jobs/$kJob/run" ] =
            ( _ ) => jsonBody( { "status": "refused", "reason": reason }, status: status );
        final result = await bloc.runNow( kJob );
        expect( result.started, isFalse, reason: reason );
        expect( result.message, startsWith( "Not started" ), reason: reason );
      }
      final captured = loadFixture( "background_jobs/run_not_operator.json" );
      adapter.handlers[ "POST /api/jobs/$kJob/run" ] =
          ( _ ) => jsonBody( captured[ "body" ], status: captured[ "status_code" ] as int );
      expect( ( await bloc.runNow( kJob ) ).message, "Run now is for the operator login only." );
      expect( adapter.captured.where( ( o ) => o.path == "/api/jobs/summary" ), isEmpty );
    } );

    test( "a transport failure is a not-started result", () async {
      adapter.handlers[ "POST /api/jobs/$kJob/run" ] =
          ( _ ) => throw DioException( requestOptions: RequestOptions(), message: "offline" );
      final result = await bloc.runNow( kJob );
      expect( result.started, isFalse );
      expect( result.message, "Run now failed: offline" );
    } );
  } );

  group( "switch flip", () {
    test( "success adopts the server's row", () async {
      serveFixtures();
      await bloc.pollOnce( CancelToken() );
      await settle();
      adapter.handlers[ "PUT /api/cron-jobs/$kJob/enabled" ] =
          ( _ ) => jsonBody( { "job": kJob, "title": "D", "enabled": false } );
      await bloc.setEnabled( kJob, false );
      await settle();
      expect( bloc.state.snapshot!.jobs.firstWhere( ( j ) => j.job == kJob ).cron!.enabled, isFalse );
    } );

    test( "a 2xx with no row re-reads", () async {
      serveFixtures();
      adapter.handlers[ "PUT /api/cron-jobs/$kJob/enabled" ] = ( _ ) => jsonBody( {} );
      await bloc.setEnabled( kJob, false );
      expect( adapter.captured.where( ( o ) => o.path == "/api/jobs/summary" ), hasLength( 1 ) );
    } );

    test( "a 403 re-reads and rethrows the server's sentence", () async {
      serveFixtures();
      adapter.handlers[ "PUT /api/cron-jobs/$kJob/enabled" ] =
          ( _ ) => jsonBody( { "detail": "Only an administrator can flip this." }, status: 403 );
      await expectLater( bloc.setEnabled( kJob, false ), throwsA( isA<FleetApiException>()
          .having( ( e ) => e.statusCode, "status", 403 ) ) );
      expect( adapter.captured.where( ( o ) => o.path == "/api/jobs/summary" ), hasLength( 1 ) );
    } );
  } );

  test( "close drops the frame subscription", () async {
    await bloc.close();
    expect( frames.hasListener, isFalse );
  } );
}

// Holds the first summary read until [release] is called; later reads go straight through.
class _GatedAdapter extends StubAdapter {
  Completer<ResponseBody>? gate = Completer<ResponseBody>();
  Completer<ResponseBody>? _held;

  void release( ResponseBody body ) => _held!.complete( body );

  @override
  Future<ResponseBody> fetch( RequestOptions options, Stream<Uint8List>? requestStream, Future? cancelFuture ) {
    final g = gate;
    if ( g != null && options.path == "/api/jobs/summary" && _held == null ) {
      captured.add( options );
      _held = g;
      return g.future;
    }
    return super.fetch( options, requestStream, cancelFuture );
  }
}
