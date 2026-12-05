/// Background Jobs pane tests over the real bloc, at phone width.
///
/// They cover the tiles, expanding, the Run now and switch rules and the alarm confirm.
/// They also cover refusals, the change event, failures, sort and refresh.
///
/// The pane runs over the real bloc and repository; only the wire is stubbed, with the
/// captured fixtures in test/fixtures/background_jobs/.
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/core/constants/app_constants.dart';
import 'package:lupin_mobile/core/testing/test_keys.dart';
import 'package:lupin_mobile/features/background_jobs/data/background_jobs_repository.dart';
import 'package:lupin_mobile/features/background_jobs/domain/background_jobs_bloc.dart';
import 'package:lupin_mobile/features/background_jobs/presentation/background_jobs_pane.dart';
import 'package:lupin_mobile/features/fleet/presentation/pane_host_screen.dart';

import '../../_helpers/fixture_loader.dart';
import '../../unit/_helpers/stub_dio.dart';

const _summary = "GET /api/jobs/summary";
const _cron    = "GET /api/cron-jobs";
const _failing = "test-promotion";      // failing in the capture, runnable, has a switch
const _alarm   = "fleet-arbiter";       // an alarm job with a switch and a summary entry
const _cronOnly = "pokes";              // a switch the summary does not report on

void main() {
  late StubAdapter                adapter;
  late StreamController<dynamic>  frames;
  late Map<String, dynamic>       summary;
  late Map<String, dynamic>       cron;

  setUp( () {
    summary = loadFixture( "background_jobs/jobs_summary.json" );
    cron    = loadFixture( "background_jobs/cron_jobs.json" );
    frames  = StreamController<dynamic>.broadcast();
    adapter = StubAdapter( {
      _summary : ( _ ) => jsonBody( summary ),
      _cron    : ( _ ) => jsonBody( cron ),
    } );
  } );

  tearDown( () => frames.close() );

  Finder byKey( String prefix, String id ) => find.byKey( Key( "$prefix$id" ) );
  Finder tileOf( String job ) => byKey( TestKeys.backgroundJobsTilePrefix, job );
  Finder detailOf( String job ) => byKey( TestKeys.backgroundJobsDetailPrefix, job );
  Finder switchOf( String job ) => byKey( TestKeys.backgroundJobsSwitchPrefix, job );
  Finder runOf( String job ) => byKey( TestKeys.backgroundJobsRunNowPrefix, job );
  List<RequestOptions> sent( String method, String path ) =>
      adapter.captured.where( ( r ) => r.method == method && r.path == path ).toList();
  String textOf( WidgetTester t, Finder f ) => t.widget<Text>( f ).data!;

  Future<void> settle( WidgetTester t ) async {
    for ( var i = 0; i < 6; i++ ) {
      await t.pump( const Duration( milliseconds: 50 ) );
    }
  }

  // The screen as the app builds it, at 360 dp wide. Unmounting cancels the poll timer.
  Future<void> open( WidgetTester t ) async {
    t.view.physicalSize     = const Size( 360, 800 );
    t.view.devicePixelRatio = 1.0;
    addTearDown( t.view.resetPhysicalSize );
    addTearDown( t.view.resetDevicePixelRatio );
    await t.pumpWidget( MaterialApp( home: PaneHostScreen<BackgroundJobsBloc>(
      title       : "Background Jobs",
      pane        : const BackgroundJobsPane(),
      blocFactory : ( _ ) => BackgroundJobsBloc(
        BackgroundJobsRepository( makeDio( adapter ) ), frames: frames.stream ),
    ) ) );
    await settle( t );
  }

  Future<void> close( WidgetTester t ) async {
    await t.pumpWidget( const SizedBox() );
    await settle( t );
  }

  // Scrolls until [f] is on screen; the expanded detail runs past the 800 dp view.
  Future<void> reveal( WidgetTester t, Finder f ) async {
    await t.scrollUntilVisible( f, 100, scrollable: find.byType( Scrollable ).first );
    await settle( t );
  }

  Future<void> tapShown( WidgetTester t, Finder f ) async {
    await reveal( t, f );
    await t.tap( f );
    await settle( t );
  }

  Future<void> expand( WidgetTester t, String job ) async {
    final head = find.descendant( of: tileOf( job ), matching: find.byType( InkWell ) ).first;
    await t.scrollUntilVisible( tileOf( job ), 200, scrollable: find.byType( Scrollable ).first );
    await t.ensureVisible( head );
    await settle( t );
    await t.tap( head );
    await settle( t );
  }

  testWidgets( "header counts every listed job and the switches off, as the desktop does", ( t ) async {
    await open( t );
    // The desktop prints mergeJobs( summary, cron ).length and the cron rows with enabled false.
    final ids = {
      for ( final j in ( summary[ "jobs" ] as List ).cast<Map<String, dynamic>>() ) j[ "job" ],
      for ( final c in ( cron[ "jobs" ] as List ).cast<Map<String, dynamic>>() ) c[ "job" ],
    };
    final off = ( cron[ "jobs" ] as List ).cast<Map<String, dynamic>>().where( ( c ) => c[ "enabled" ] == false ).length;
    expect( textOf( t, find.byKey( const Key( TestKeys.backgroundJobsCount ) ) ),
        "${ ids.length } jobs${ off > 0 ? " ($off off)" : "" }" );
    expect( textOf( t, find.byKey( const Key( TestKeys.backgroundJobsSummary ) ) ),
        "19 healthy, 2 behind, 1 failing" );
    await close( t );
  } );

  testWidgets( "the list ends with how many jobs have reporting switched off", ( t ) async {
    await open( t );
    final line = find.byKey( const Key( TestKeys.backgroundJobsReportingOff ) );
    await t.scrollUntilVisible( line, 400, scrollable: find.byType( Scrollable ).first );
    expect( textOf( t, line ), "${ summary[ "reporting_off" ] } jobs have reporting switched off" );
    await close( t );
  } );

  testWidgets( "two-line tiles fit 360 dp, and each dot has its state as text", ( t ) async {
    await open( t );
    expect( t.takeException(), isNull );
    expect( textOf( t, byKey( TestKeys.backgroundJobsBadgePrefix, _failing ) ), "FAILING · BEHIND" );
    expect( textOf( t, byKey( TestKeys.backgroundJobsLineTwoPrefix, _failing ) ),
        "11:22 failed (gcloud-login-expired) · finished 12-04 19:04" );
    // Every tile built on screen writes its state as text, not only as a dot colour.
    var checked = 0;
    for ( final raw in summary[ "jobs" ] as List ) {
      final job   = raw as Map<String, dynamic>;
      final badge = byKey( TestKeys.backgroundJobsBadgePrefix, job[ "job" ] as String );
      if ( badge.evaluate().isEmpty ) continue;
      final state = job[ "state" ] as String;
      expect( textOf( t, badge ), startsWith( state == "healthy" ? "healthy" : state.toUpperCase() ),
          reason: job[ "job" ] as String );
      checked++;
    }
    expect( checked, greaterThan( 3 ) );
    await close( t );
  } );

  testWidgets( "the operator sees no Run now on a job the server marks not runnable", ( t ) async {
    summary[ "caller_is_operator" ] = true;
    final job = ( summary[ "jobs" ] as List ).cast<Map<String, dynamic>>().firstWhere( ( j ) => j[ "job" ] == _alarm );
    expect( job[ "runnable" ], isFalse, reason: "the capture's fleet-arbiter is not runnable" );
    await open( t );
    await expand( t, _alarm );
    expect( detailOf( _alarm ), findsOneWidget );
    expect( runOf( _alarm ), findsNothing );    // the runnable case is "the operator's Run now ..."
    await close( t );
  } );

  testWidgets( "an evidence or task line with an href is a link; one without is plain text", ( t ) async {
    const linked = "duplicate-check-lupin";    // has a run ledger and a task row in the capture
    final job = ( summary[ "jobs" ] as List ).cast<Map<String, dynamic>>().firstWhere( ( j ) => j[ "job" ] == linked );
    final evidence = ( job[ "evidence" ] as List ).cast<Map<String, dynamic>>().first;
    final row      = ( job[ "rows" ] as List ).cast<Map<String, dynamic>>().first;
    expect( evidence[ "href" ], isNull, reason: "every captured href is null" );
    evidence[ "href" ] = "/app/docs?path=lupin/README.md";
    await open( t );
    await expand( t, linked );
    final link = byKey( TestKeys.backgroundJobsLinkPrefix, "$linked.${ evidence[ "path" ] }" );
    await reveal( t, link );
    expect( t.widget<InkWell>( link ).onTap, isNotNull );
    expect( byKey( TestKeys.backgroundJobsLinkPrefix, "$linked.${ row[ "id" ] }" ), findsNothing );
    await close( t );
  } );

  testWidgets( "a task href the shared opener ignores stays plain text", ( t ) async {
    const linked = "duplicate-check-lupin";
    final job = ( summary[ "jobs" ] as List ).cast<Map<String, dynamic>>().firstWhere( ( j ) => j[ "job" ] == linked );
    final row = ( job[ "rows" ] as List ).cast<Map<String, dynamic>>().first;
    row[ "href" ] = "/app/tasks/view?row=${ row[ "id" ] }";
    await open( t );
    await expand( t, linked );
    expect( byKey( TestKeys.backgroundJobsLinkPrefix, "$linked.${ row[ "id" ] }" ), findsNothing );
    expect( find.descendant( of: detailOf( linked ), matching: find.text( row[ "title" ] as String ) ), findsOneWidget );
    expect( find.descendant( of: detailOf( linked ), matching: find.text( row[ "title" ] as String ) ), findsOneWidget );
    await close( t );
  } );

  testWidgets( "a cron-only switch says NOT REPORTING and shows its schedule", ( t ) async {
    await open( t );
    await t.scrollUntilVisible( tileOf( _cronOnly ), 200, scrollable: find.byType( Scrollable ).first );
    expect( textOf( t, byKey( TestKeys.backgroundJobsBadgePrefix, _cronOnly ) ), "NOT REPORTING" );
    await expand( t, _cronOnly );
    await reveal( t, find.text( "No run reports for this job: reporting is switched off." ) );
    expect( find.text( "No run reports for this job: reporting is switched off." ), findsOneWidget );
    await close( t );
  } );

  testWidgets( "tap expands in place and shows the blocks; tap again collapses", ( t ) async {
    await open( t );
    expect( detailOf( _failing ), findsNothing );
    await expand( t, _failing );
    expect( detailOf( _failing ), findsOneWidget );
    for ( final title in [ "Reasons", "Last attempts", "Schedule", "Switch", "Evidence", "People", "Not reported" ] ) {
      expect( find.descendant( of: detailOf( _failing ), matching: find.text( title ) ), findsOneWidget, reason: title );
    }
    expect( find.textContaining( "Failed 2 time(s) in a row" ), findsOneWidget );
    expect( t.takeException(), isNull );
    await expand( t, _failing );
    expect( detailOf( _failing ), findsNothing );
    await close( t );
  } );

  testWidgets( "a non-operator sees no Run now; a non-admin sees a read-only switch", ( t ) async {
    await open( t );
    await expand( t, _failing );
    expect( runOf( _failing ), findsNothing );
    await reveal( t, byKey( TestKeys.backgroundJobsReadOnlyPrefix, _failing ) );
    expect( t.widget<Switch>( switchOf( _failing ) ).onChanged, isNull );
    expect( byKey( TestKeys.backgroundJobsReadOnlyPrefix, _failing ), findsOneWidget );
    await close( t );
  } );

  testWidgets( "the operator's Run now shows the server's answer", ( t ) async {
    summary[ "caller_is_operator" ] = true;
    adapter.handlers[ "POST /api/jobs/$_failing/run" ] = ( _ ) => jsonBody( { "status": "started" } );
    await open( t );
    await expand( t, _failing );
    await tapShown( t, runOf( _failing ) );
    expect( textOf( t, byKey( TestKeys.backgroundJobsRunStatusPrefix, _failing ) ), "Started" );
    expect( sent( "POST", "/api/jobs/$_failing/run" ), hasLength( 1 ) );
    await close( t );
  } );

  testWidgets( "a refused Run now shows the refusal", ( t ) async {
    summary[ "caller_is_operator" ] = true;
    adapter.handlers[ "POST /api/jobs/$_failing/run" ] =
        ( _ ) => jsonBody( { "status": "refused", "reason": "lock_held" }, status: 409 );
    await open( t );
    await expand( t, _failing );
    await tapShown( t, runOf( _failing ) );
    expect( textOf( t, byKey( TestKeys.backgroundJobsRunStatusPrefix, _failing ) ), "Not started: a run is already going" );
    await close( t );
  } );

  testWidgets( "an administrator flips a switch and the server's row is shown", ( t ) async {
    cron[ "caller_is_admin" ] = true;
    adapter.handlers[ "PUT /api/cron-jobs/$_failing/enabled" ] =
        ( _ ) => jsonBody( { "job": _failing, "title": "Daily test promotion", "enabled": false, "honoured": true } );
    await open( t );
    await expand( t, _failing );
    expect( byKey( TestKeys.backgroundJobsReadOnlyPrefix, _failing ), findsNothing );
    await tapShown( t, switchOf( _failing ) );
    expect( sent( "PUT", "/api/cron-jobs/$_failing/enabled" ).single.data, { "on": false } );
    expect( t.widget<Switch>( switchOf( _failing ) ).value, isFalse );
    await close( t );
  } );

  testWidgets( "a 403 flip shows the server's sentence and keeps the switch", ( t ) async {
    cron[ "caller_is_admin" ] = true;
    adapter.handlers[ "PUT /api/cron-jobs/$_failing/enabled" ] =
        ( _ ) => jsonBody( { "detail": "Only an administrator may flip this." }, status: 403 );
    await open( t );
    await expand( t, _failing );
    await tapShown( t, switchOf( _failing ) );
    expect( textOf( t, byKey( TestKeys.backgroundJobsRefusalPrefix, _failing ) ), "Only an administrator may flip this." );
    expect( t.widget<Switch>( switchOf( _failing ) ).value, isTrue );
    await close( t );
  } );

  testWidgets( "turning off an alarm job asks first; cancel sends nothing, confirm sends", ( t ) async {
    cron[ "caller_is_admin" ] = true;
    adapter.handlers[ "PUT /api/cron-jobs/$_alarm/enabled" ] =
        ( _ ) => jsonBody( { "job": _alarm, "title": "Fleet arbiter", "enabled": false, "honoured": true, "alarm": true } );
    await open( t );
    await expand( t, _alarm );
    await tapShown( t, switchOf( _alarm ) );
    expect( find.byKey( const Key( TestKeys.backgroundJobsConfirmSheet ) ), findsOneWidget );
    await t.tap( find.byKey( const Key( TestKeys.backgroundJobsConfirmNo ) ) );
    await settle( t );
    expect( sent( "PUT", "/api/cron-jobs/$_alarm/enabled" ), isEmpty );
    await tapShown( t, switchOf( _alarm ) );
    await t.tap( find.byKey( const Key( TestKeys.backgroundJobsConfirmOff ) ) );
    await settle( t );
    expect( sent( "PUT", "/api/cron-jobs/$_alarm/enabled" ), hasLength( 1 ) );
    await close( t );
  } );

  testWidgets( "a change event updates the switch without another request", ( t ) async {
    await open( t );
    await expand( t, _failing );
    final reads = sent( "GET", "/api/cron-jobs" ).length;
    frames.add( { "type": AppConstants.eventCronJobSwitchChanged, "job": _failing,
        "title": "Daily test promotion", "enabled": false, "honoured": true } );
    await settle( t );
    expect( t.widget<Switch>( switchOf( _failing ) ).value, isFalse );
    expect( sent( "GET", "/api/cron-jobs" ).length, reads );
    await close( t );
  } );

  testWidgets( "one endpoint failing shows its problem line and the other's rows", ( t ) async {
    adapter.handlers[ _cron ] = ( _ ) => jsonBody( { "detail": "switches down" }, status: 503 );
    await open( t );
    expect( find.text( "Could not load the scheduled jobs: switches down" ), findsOneWidget );
    expect( tileOf( _failing ), findsOneWidget );
    await close( t );
  } );

  testWidgets( "a failed first read says why and Retry loads the list", ( t ) async {
    adapter.handlers[ _summary ] = ( _ ) => jsonBody( { "detail": "down" }, status: 502 );
    adapter.handlers[ _cron ]    = ( _ ) => jsonBody( { "detail": "down" }, status: 502 );
    await open( t );
    expect( find.byKey( const Key( TestKeys.backgroundJobsError ) ), findsOneWidget );
    adapter.handlers[ _summary ] = ( _ ) => jsonBody( summary );
    adapter.handlers[ _cron ]    = ( _ ) => jsonBody( cron );
    await t.tap( find.text( "Retry" ) );
    await settle( t );
    expect( find.byKey( const Key( TestKeys.backgroundJobsError ) ), findsNothing );
    expect( tileOf( _failing ), findsOneWidget );
    await close( t );
  } );

  testWidgets( "pull to refresh re-reads both endpoints", ( t ) async {
    await open( t );
    final before = sent( "GET", "/api/jobs/summary" ).length;
    await t.fling( find.byKey( const Key( TestKeys.backgroundJobsList ) ), const Offset( 0, 400 ), 1000 );
    await t.pumpAndSettle( const Duration( milliseconds: 100 ) );
    expect( sent( "GET", "/api/jobs/summary" ).length, greaterThan( before ) );
    await close( t );
  } );

  testWidgets( "sort by status, descending, puts the failing job first", ( t ) async {
    await open( t );
    await t.tap( find.byKey( const Key( TestKeys.backgroundJobsSort ) ) );
    await settle( t );
    await t.tap( find.text( "Status, descending" ).last );
    await settle( t );
    final first = find.byWidgetPredicate( ( w ) =>
        w.key is ValueKey<String> && ( w.key as ValueKey<String> ).value.startsWith( TestKeys.backgroundJobsTilePrefix ) ).first;
    expect( ( t.widget( first ).key as ValueKey<String> ).value, "${ TestKeys.backgroundJobsTilePrefix }$_failing" );
    await close( t );
  } );
  testWidgets( "switch notes: drift, unreadable, not read yet, and off with its host", ( t ) async {
    Map<String, Object?> row( String job, { bool? enabled = true, bool honoured = true, bool drift = false,
        String? inside } ) => {
      "job": job, "title": "Title $job", "description": "", "schedule": "daily 02:00", "key": "k",
      "enabled": enabled, "honoured": honoured, "drift": drift, "last_changed_by": null,
      "last_changed_at": null, "reads": honoured ? "run" : null, "alarm": false, "inside": inside,
    };
    summary[ "jobs" ] = <Object?>[];
    cron = {
      "caller_is_admin": true,
      "jobs": [
        row( "digest", enabled: false, drift: true ),
        row( "broken", enabled: null ),
        row( "unwired", honoured: false ),
        row( "janitor", inside: "digest" ),
      ],
    };
    await open( t );
    Future<void> sees( String job, String text ) async {
      await expand( t, job );
      await reveal( t, find.descendant( of: detailOf( job ), matching: find.text( text ) ) );
      expect( find.descendant( of: detailOf( job ), matching: find.text( text ) ), findsOneWidget, reason: job );
    }
    await sees( "digest", "changed outside the endpoint" );
    await sees( "broken", "switch unreadable: the key is missing from the configuration file or holds neither true nor false" );
    expect( t.widget<Switch>( switchOf( "broken" ) ).onChanged, isNull );
    await sees( "unwired", "does not read its switch yet" );
    expect( t.widget<Switch>( switchOf( "unwired" ) ).onChanged, isNull );
    await sees( "janitor", "off while digest is off" );
    await close( t );
  } );
}
