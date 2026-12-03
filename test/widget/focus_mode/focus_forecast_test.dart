/// The answer forecast on a focus-mode question: closed on every card type, display only.
library;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lupin_mobile/core/di/service_locator.dart';
import 'package:lupin_mobile/core/testing/test_keys.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_bloc.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_event.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_state.dart';
import 'package:lupin_mobile/features/focus_mode/presentation/focus_chat_pane.dart';
import 'package:lupin_mobile/features/notifications/data/notification_models.dart';
import 'package:lupin_mobile/features/notifications/domain/prediction_seen_tracker.dart';
import 'package:lupin_mobile/services/notification_filter/notification_stop_list.dart';

class _MockFocusBloc extends MockBloc<FocusChatEvent, FocusChatState> implements FocusChatBloc {}

const String _sender = 'claude.code@lupin-mobile.deepily.ai#fe56dccd';

const _hint = <String, dynamic>{
  'state': 'ready', 'retrieval_metric': 'dot', 'confidence': 0.9,
  'predicted_value': 'yes', 'strategy': 'nearest', 'category': 'c',
};

NotificationItem _ask( String type, { Map<String, dynamic>? options } ) => NotificationItem(
  id: 'a1', message: 'Proceed?', type: 'task', priority: 'high', senderId: _sender,
  timestamp: DateTime( 2026, 12, 2, 19, 0 ), played: true, playCount: 0,
  responseRequested: true, responseType: type, responseOptions: options,
  suppressDing: true, displayQualifierWidget: false, predictionHint: _hint,
);

Finder get _toggle => find.byKey( const Key( '${TestKeys.forecastTogglePrefix}a1' ) );
Finder get _body   => find.byKey( const Key( '${TestKeys.forecastBodyPrefix}a1' ) );

void main() {
  late _MockFocusBloc         bloc;
  late NotificationStopList   sl;
  late List<( String, bool )> calls;

  setUpAll( () => registerFallbackValue( const FocusSenderSelected( 'f' ) ) );

  setUp( () async {
    SharedPreferences.setMockInitialValues( {} );
    sl    = NotificationStopList( await SharedPreferences.getInstance() );
    bloc  = _MockFocusBloc();
    calls = [];
    ServiceLocator.instance.registerSingleton<PredictionSeenTracker>(
      PredictionSeenTracker( ( id, opened ) async => calls.add( ( id, opened ) ) ) );
  } );

  tearDown( () => ServiceLocator.instance.unregister<PredictionSeenTracker>() );

  Future<void> pumpWith( WidgetTester tester, FocusMessage msg ) async {
    final st = const FocusChatState.initial().copyWith(
      senderOrder: const [ _sender ], focusedSender: _sender, hydration: FocusHydration.ready,
      windows: { _sender: [ msg ] } );
    whenListen( bloc, Stream<FocusChatState>.fromIterable( [ st ] ), initialState: st );
    await tester.pumpWidget( MaterialApp( home: Scaffold( body: BlocProvider<FocusChatBloc>.value(
      value: bloc, child: FocusChatPane( userEmail: 'rick@test.com', stopList: sl ) ) ) ) );
    await tester.pump();
  }

  final cards = <String, NotificationItem>{
    'yes/no'          : _ask( 'yes_no' ),
    'multiple choice' : _ask( 'multiple_choice', options: { 'options': [ 'red', 'blue' ] } ),
    'open text'       : _ask( 'open_ended' ),
    'batch'           : _ask( 'open_ended_batch', options: { 'questions': [ { 'question': 'Q?', 'header': 'H' } ] } ),
  };

  for ( final card in cards.entries ) {
    testWidgets( 'the ${card.key} card opens with the forecast closed, and opening it answers nothing', ( tester ) async {
      await pumpWith( tester, FocusMessage( item: card.value ) );
      expect( _toggle, findsOneWidget );
      expect( _body, findsNothing );

      await tester.ensureVisible( _toggle );
      await tester.tap( _toggle );
      await tester.pump();

      expect( _body, findsOneWidget );
      verifyNever( () => bloc.add( any() ) );
      for ( final field in tester.widgetList<TextField>( find.byType( TextField ) ) ) {
        expect( field.controller?.text ?? '', isEmpty, reason: 'the forecast never fills a draft' );
      }
      expect( calls, [ ( 'a1', false ), ( 'a1', true ) ] );
    } );
  }

  testWidgets( 'an answered card shows no forecast', ( tester ) async {
    await pumpWith( tester, FocusMessage( item: _ask( 'yes_no' ), answered: true ) );
    expect( _toggle, findsNothing );
    expect( calls, isEmpty );
  } );
}
