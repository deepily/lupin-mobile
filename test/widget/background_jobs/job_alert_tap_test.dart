/// A tap on a job alert opens Background Jobs on that job, expanded.
///
/// It is checked from the Focus chat bubble and from the inbox's conversation card. The
/// capture login receives no job alerts, so no alert frame was captured. Each alert is
/// built the way the arbiter's job alert watcher writes it, from a captured summary entry.
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lupin_mobile/core/testing/test_keys.dart';
import 'package:lupin_mobile/features/background_jobs/data/background_jobs_repository.dart';
import 'package:lupin_mobile/features/background_jobs/presentation/background_jobs_pane.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_bloc.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_state.dart';
import 'package:lupin_mobile/features/focus_mode/presentation/focus_chat_pane.dart';
import 'package:lupin_mobile/features/notifications/data/notification_models.dart';
import 'package:lupin_mobile/features/notifications/domain/notification_bloc.dart';
import 'package:lupin_mobile/features/notifications/domain/notification_state.dart';
import 'package:lupin_mobile/features/notifications/presentation/conversation_screen.dart';
import 'package:lupin_mobile/services/notification_audio/notification_preferences.dart';
import 'package:lupin_mobile/services/websocket/websocket_service.dart';

import '../../_harness/test_app.dart';
import '../../_helpers/fixture_loader.dart';
import '../../unit/_helpers/stub_dio.dart';

class _MockFocusBloc extends Mock implements FocusChatBloc {}
class _MockWs        extends Mock implements WebSocketService {}

const String _sender = "lupin-arbiter-app-8001";

// A job late in A-to-Z order, so the pane has to scroll to reach it.
const String _job = "worktree-census";

void main() {
  setUpAll( registerHarnessFallbacks );

  late Map<String, dynamic> summary;
  late String               alertText;

  setUp( () {
    summary = loadFixture( "background_jobs/jobs_summary.json" );
    final entry = ( summary[ "jobs" ] as List ).cast<Map<String, dynamic>>().firstWhere(
        ( j ) => j[ "job" ] == _job );
    final reasons = entry[ "reasons" ] as List;
    final reason  = reasons.isEmpty ? "no reason recorded" : ( reasons.first as Map )[ "text" ];
    alertText = "Background job ${ entry[ "title" ] } is BEHIND: $reason";

    final adapter = StubAdapter( {
      "GET /api/jobs/summary" : ( _ ) => jsonBody( summary ),
      "GET /api/cron-jobs"    : ( _ ) => jsonBody( loadFixture( "background_jobs/cron_jobs.json" ) ),
    } );
    final ws = _MockWs();
    when( () => ws.stream ).thenAnswer( ( _ ) => const Stream.empty() );
    GetIt.instance
      ..registerSingleton<BackgroundJobsRepository>( BackgroundJobsRepository( makeDio( adapter ) ) )
      ..registerSingleton<WebSocketService>( ws );
  } );

  tearDown( () => GetIt.instance.reset() );

  Future<void> settle( WidgetTester t ) async {
    for ( var i = 0; i < 12; i++ ) {
      await t.pump( const Duration( milliseconds: 50 ) );
    }
  }

  void phone( WidgetTester t ) {
    t.view.physicalSize     = const Size( 360, 800 );
    t.view.devicePixelRatio = 1.0;
    addTearDown( t.view.resetPhysicalSize );
    addTearDown( t.view.resetDevicePixelRatio );
  }

  String focusedKey() => _job;

  // The pane is open, the alerted job's detail is built and on screen.
  void expectOpenedOnJob( WidgetTester t ) {
    expect( find.byType( BackgroundJobsPane ), findsOneWidget );
    final detail = find.byKey( Key( "${ TestKeys.backgroundJobsDetailPrefix }${ focusedKey() }" ) );
    expect( detail, findsOneWidget );
    final box = t.getRect( find.byKey( Key( "${ TestKeys.backgroundJobsTilePrefix }${ focusedKey() }" ) ) );
    expect( box.top, lessThan( 800 ), reason: "the tile was scrolled into view" );
  }

  Future<FocusChatBloc> focusBloc( String type, String message ) async {
    final bloc = _MockFocusBloc();
    when( () => bloc.close() ).thenAnswer( ( _ ) async {} );
    final item = NotificationItem(
      id: "a1", message: message, type: type, priority: "high", senderId: _sender,
      timestamp: DateTime( 2026, 12, 5, 9 ), played: true, playCount: 0, responseRequested: false,
      suppressDing: true, displayQualifierWidget: false,
    );
    when( () => bloc.state ).thenReturn( const FocusChatState.initial().copyWith(
      senderOrder   : const [ _sender ],
      focusedSender : _sender,
      windows       : { _sender: [ FocusMessage( item: item ) ] },
      hydration     : FocusHydration.ready,
      asOf          : DateTime( 2026, 12, 5, 9 ),
    ) );
    when( () => bloc.stream ).thenAnswer( ( _ ) => const Stream<FocusChatState>.empty() );
    return bloc;
  }

  Future<void> mountFocus( WidgetTester t, FocusChatBloc bloc ) async {
    SharedPreferences.setMockInitialValues( {} );
    final prefs = NotificationPreferences( await SharedPreferences.getInstance() );
    phone( t );
    await t.pumpWidget( MaterialApp( home: Scaffold( body: BlocProvider<FocusChatBloc>.value(
      value : bloc,
      child : FocusChatPane( userEmail: "rick@test.com", prefs: prefs ),
    ) ) ) );
    await t.pump();
  }

  testWidgets( "tapping a job alert in the Focus chat opens the pane on that job, expanded", ( t ) async {
    await mountFocus( t, await focusBloc( "alert", alertText ) );
    await t.tap( find.byKey( const Key( "${ TestKeys.focusBubblePrefix }a1" ) ) );
    await settle( t );
    expectOpenedOnJob( t );
    await t.pumpWidget( const SizedBox() );
    await settle( t );
  } );

  testWidgets( "tapping any other bubble opens nothing", ( t ) async {
    await mountFocus( t, await focusBloc( "task", alertText ) );
    await t.tap( find.byKey( const Key( "${ TestKeys.focusBubblePrefix }a1" ) ) );
    await settle( t );
    expect( find.byType( BackgroundJobsPane ), findsNothing );
  } );

  testWidgets( "the inbox shows the alert, and a tap opens the pane on that job", ( t ) async {
    final bloc = MockNotificationBloc();
    whenListen(
      bloc,
      Stream<NotificationState>.fromIterable( [
        NotificationsConversationLoaded( senderId: _sender, userEmail: "u@x.y", messages: [
          ConversationMessage(
            id: "c-1", senderId: _sender, message: alertText, type: "alert", priority: "medium",
            state: "delivered", isHidden: false, responseRequested: false, timestamp: DateTime( 2026, 12, 5, 9 ),
          ),
        ] ),
      ] ),
      initialState: const NotificationsInitial(),
    );
    phone( t );
    await t.pumpWidget( testApp(
      authBloc       : MockAuthBloc(),
      extraProviders : [ BlocProvider<NotificationBloc>.value( value: bloc ) ],
      child          : const ConversationScreen( senderId: _sender, userEmail: "u@x.y" ),
    ) );
    await t.pump();
    expect( find.text( alertText ), findsOneWidget );
    await t.tap( find.text( alertText ) );
    await settle( t );
    expectOpenedOnJob( t );
    await t.pumpWidget( const SizedBox() );
    await settle( t );
  } );

  testWidgets( "an alert naming a target opens the job that holds it, expanded", ( t ) async {
    // The capture has no targets, so one is added to a captured job, as the fixture README says.
    final job = ( summary[ "jobs" ] as List ).cast<Map<String, dynamic>>().firstWhere( ( j ) => j[ "job" ] == _job );
    job[ "targets" ] = [ { ...job, "target": "lupin-mobile", "targets": <Object?>[] } ];
    await mountFocus( t, await focusBloc( "alert", "Background job ${ job[ "title" ] } (lupin-mobile) is BEHIND: late" ) );
    await t.tap( find.byKey( const Key( "${ TestKeys.focusBubblePrefix }a1" ) ) );
    await settle( t );
    expectOpenedOnJob( t );
    await t.pumpWidget( const SizedBox() );
    await settle( t );
  } );

  testWidgets( "an alert naming no known job opens the pane at the top, nothing expanded", ( t ) async {
    await mountFocus( t, await focusBloc( "alert", "Background job No such job is FAILING: gone" ) );
    await t.tap( find.byKey( const Key( "${ TestKeys.focusBubblePrefix }a1" ) ) );
    await settle( t );
    expect( find.byType( BackgroundJobsPane ), findsOneWidget );
    expect( find.byWidgetPredicate( ( w ) => w.key.toString().contains( TestKeys.backgroundJobsDetailPrefix ) ),
        findsNothing );
    await t.pumpWidget( const SizedBox() );
    await settle( t );
  } );
}
