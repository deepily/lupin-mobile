/// Scheduled Jobs: the list, the switch, the admin rule, a refusal and the change event.
///
/// The pane runs over the real bloc and repository; only the wire is stubbed. Row shapes
/// follow `build_row` in lupin's `cosa/rest/cron_job_switches.py`.
library;

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/core/testing/test_keys.dart';
import 'package:lupin_mobile/features/fleet/presentation/pane_host_screen.dart';
import 'package:lupin_mobile/features/scheduled_jobs/data/cron_job_repository.dart';
import 'package:lupin_mobile/features/scheduled_jobs/domain/scheduled_jobs_bloc.dart';
import 'package:lupin_mobile/features/scheduled_jobs/presentation/scheduled_jobs_pane.dart';

import '../../unit/_helpers/stub_dio.dart';

const _list      = "GET /api/cron-jobs";
const _putBackup = "PUT /api/cron-jobs/backup/enabled";
const _putAlarm  = "PUT /api/cron-jobs/watchdog/enabled";
const _refusedBy = "Only an administrator may flip a scheduled job's switch.";

Map<String, Object?> _row( String job, {
  bool? enabled = true,
  bool honoured = true,
  bool alarm = false,
  bool drift = false,
  String? inside,
  String? by,
} ) => {
  "job"             : job,
  "title"           : "Title $job",
  "description"     : "Does $job",
  "schedule"        : "daily 02:00",
  "key"             : "cron job $job enabled",
  "enabled"         : enabled,
  "honoured"        : honoured,
  "drift"           : drift,
  "last_changed_by" : by,
  "last_changed_at" : by == null ? null : "2026-11-30T12:34:56.000000-05:00",
  "reads"           : honoured ? "run" : null,
  "alarm"           : alarm,
  "inside"          : inside,
};

void main() {
  late StubAdapter                   adapter;
  late StreamController<dynamic>     frames;
  late List<Map<String, Object?>>    rows;
  late bool                          isAdmin;

  setUp( () {
    rows    = [ _row( "backup", by: "rick@example.com" ), _row( "watchdog", alarm: true ) ];
    isAdmin = true;
    frames  = StreamController<dynamic>.broadcast();
    adapter = StubAdapter( {
      _list : ( _ ) => jsonBody( { "jobs": rows, "caller_is_admin": isAdmin } ),
    } );
  } );

  tearDown( () => frames.close() );

  Finder switchOf( String job ) =>
      find.byKey( Key( "${ TestKeys.scheduledJobsSwitchPrefix }$job" ) );
  SwitchListTile tile( WidgetTester t, String job ) =>
      t.widget<SwitchListTile>( switchOf( job ) );
  String stateLine( WidgetTester t, String job ) => t.widget<Text>(
      find.byKey( Key( "${ TestKeys.scheduledJobsStatePrefix }$job" ) ) ).data!;
  List<RequestOptions> sent( String method ) =>
      adapter.captured.where( ( r ) => r.method == method ).toList();

  Future<void> settle( WidgetTester t ) async {
    for ( var i = 0; i < 6; i++ ) {
      await t.pump( const Duration( milliseconds: 50 ) );
    }
  }

  // The screen as the app builds it. Unmounting at the end cancels the poll timer.
  Future<void> open( WidgetTester t ) async {
    t.view.physicalSize     = const Size( 360, 800 );
    t.view.devicePixelRatio = 1.0;
    addTearDown( t.view.resetPhysicalSize );
    addTearDown( t.view.resetDevicePixelRatio );
    await t.pumpWidget( MaterialApp( home: PaneHostScreen<ScheduledJobsBloc>(
      title       : "Scheduled Jobs",
      pane        : const ScheduledJobsPane(),
      blocFactory : ( _ ) => ScheduledJobsBloc(
        CronJobRepository( makeDio( adapter ) ), frames: frames.stream ),
    ) ) );
    await settle( t );
  }

  Future<void> close( WidgetTester t ) async {
    await t.pumpWidget( const SizedBox() );
    await settle( t );
  }

  testWidgets( "lists every job with its state, schedule and last change", ( t ) async {
    rows = [
      _row( "backup", by: "rick@example.com" ),
      _row( "digest", enabled: false, drift: true ),
      _row( "broken", enabled: null ),
      _row( "unwired", honoured: false ),
      _row( "janitor", inside: "digest" ),
    ];
    await open( t );

    expect( stateLine( t, "backup" ), "ON · daily 02:00" );
    expect( stateLine( t, "digest" ), "OFF · daily 02:00" );
    expect( stateLine( t, "broken" ), "UNKNOWN · daily 02:00" );
    expect( tile( t, "backup" ).value, isTrue );
    expect( tile( t, "digest" ).value, isFalse );
    expect( find.text( "Changed by rick@example.com, 2026-11-30 12:34" ), findsOneWidget );
    expect( find.text( "Changed outside the app" ), findsOneWidget );
    expect( find.text( "Switch unreadable in the configuration file" ), findsOneWidget );
    expect( find.text( "Does not read its switch yet" ), findsOneWidget );
    expect( find.text( "Off while digest is off" ), findsOneWidget );
    // Nothing to flip: no readable key, or nothing reads it.
    expect( tile( t, "broken" ).onChanged, isNull );
    expect( tile( t, "unwired" ).onChanged, isNull );
    await close( t );
  } );

  testWidgets( "an administrator flips a switch and the server's row is shown", ( t ) async {
    adapter.handlers[ _putBackup ] = ( _ ) => jsonBody( _row( "backup", enabled: false ) );
    await open( t );
    expect( find.byKey( const Key( TestKeys.scheduledJobsAdminOnly ) ), findsNothing );

    await t.tap( switchOf( "backup" ) );
    await settle( t );

    expect( sent( "PUT" ).single.data, { "on": false } );
    expect( tile( t, "backup" ).value, isFalse );
    expect( stateLine( t, "backup" ), "OFF · daily 02:00" );
    await close( t );
  } );

  testWidgets( "a non-admin login sees the state and every switch is disabled", ( t ) async {
    isAdmin = false;
    await open( t );

    expect( stateLine( t, "backup" ), "ON · daily 02:00" );
    expect( tile( t, "backup" ).onChanged, isNull );
    expect( tile( t, "watchdog" ).onChanged, isNull );
    expect( find.byKey( const Key( TestKeys.scheduledJobsAdminOnly ) ), findsOneWidget );

    await t.tap( switchOf( "backup" ) );
    await settle( t );
    expect( sent( "PUT" ), isEmpty );
    await close( t );
  } );

  testWidgets( "a 403 shows the server's sentence, keeps the state and re-reads", ( t ) async {
    adapter.handlers[ _putBackup ] = ( _ ) {
      isAdmin = false;
      return jsonBody( { "detail": _refusedBy }, status: 403 );
    };
    await open( t );

    await t.tap( switchOf( "backup" ) );
    await settle( t );

    expect( find.text( _refusedBy ), findsOneWidget );
    expect( tile( t, "backup" ).value, isTrue );
    // The re-read says this login is no administrator, so the switch is now disabled.
    expect( tile( t, "backup" ).onChanged, isNull );
    expect( sent( "GET" ), hasLength( 2 ) );
    await close( t );
  } );

  testWidgets( "a change event updates its row without another request", ( t ) async {
    await open( t );

    frames.add( {
      "type": "cron_job_switch_changed", "timestamp": "2026-11-30T21:00:00",
      ..._row( "backup", enabled: false, by: "other@example.com" ),
    } );
    await settle( t );

    expect( tile( t, "backup" ).value, isFalse );
    expect( find.text( "Changed by other@example.com, 2026-11-30 12:34" ), findsOneWidget );
    expect( tile( t, "watchdog" ).value, isTrue );
    expect( sent( "GET" ), hasLength( 1 ) );
    await close( t );
  } );

  testWidgets( "other frames and unknown jobs leave the list alone", ( t ) async {
    await open( t );

    frames
      ..add( { "type": "notification_queue_update", ..._row( "backup", enabled: false ) } )
      ..add( { "type": "cron_job_switch_changed", ..._row( "nobody", enabled: false ) } )
      ..add( "not a map" );
    await settle( t );

    expect( tile( t, "backup" ).value, isTrue );
    expect( switchOf( "nobody" ), findsNothing );
    await close( t );
  } );

  testWidgets( "turning off an alarm job asks first; cancel sends nothing", ( t ) async {
    adapter.handlers[ _putAlarm ] = ( _ ) => jsonBody( _row( "watchdog", enabled: false, alarm: true ) );
    await open( t );

    await t.tap( switchOf( "watchdog" ) );
    await settle( t );
    await t.tap( find.text( "Cancel" ) );
    await settle( t );
    expect( sent( "PUT" ), isEmpty );
    expect( tile( t, "watchdog" ).value, isTrue );

    await t.tap( switchOf( "watchdog" ) );
    await settle( t );
    await t.tap( find.byKey( const Key( TestKeys.scheduledJobsConfirmOff ) ) );
    await settle( t );
    expect( sent( "PUT" ).single.data, { "on": false } );
    expect( tile( t, "watchdog" ).value, isFalse );
    await close( t );
  } );

  testWidgets( "a failed first read says why and Retry loads the list", ( t ) async {
    var fail = true;
    adapter.handlers[ _list ] = ( _ ) => fail
        ? jsonBody( { "detail": "job registry unusable: boom" }, status: 500 )
        : ResponseBody.fromString(
            jsonEncode( { "jobs": rows, "caller_is_admin": true } ), 200,
            headers: { Headers.contentTypeHeader: [ Headers.jsonContentType ] } );
    await open( t );
    expect( find.text( "job registry unusable: boom" ), findsOneWidget );

    fail = false;
    await t.tap( find.text( "Retry" ) );
    await settle( t );
    expect( find.byKey( const Key( TestKeys.scheduledJobsError ) ), findsNothing );
    expect( switchOf( "backup" ), findsOneWidget );
    await close( t );
  } );

  test( "a change that lands during a read wins over the read's older copy", () async {
    final bloc = ScheduledJobsBloc(
      CronJobRepository( makeDio( adapter ) ), frames: frames.stream );
    await bloc.pollOnce( CancelToken() );
    await pumpEventQueue();

    // The second read answers with the old row, after the event has already arrived.
    adapter.handlers[ _list ] = ( _ ) {
      frames.add( { "type": "cron_job_switch_changed", ..._row( "backup", enabled: false ) } );
      return jsonBody( { "jobs": rows, "caller_is_admin": true } );
    };
    await bloc.pollOnce( CancelToken() );
    await pumpEventQueue();

    expect( bloc.state.list!.jobs.first.enabled, isFalse );
    await bloc.close();
    expect( frames.hasListener, isFalse );
  } );
}
