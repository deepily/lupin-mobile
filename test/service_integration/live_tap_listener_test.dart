/// The live notification tap path, through the real `LupinMobileApp`.
///
/// A tap with a sender is revealed and marked handled. A tap without one is revealed nowhere and
/// is not marked handled.
///
/// The real router never emits a sender-less tap, so a fake one stands in to put the app's own
/// guard under test.
library;

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import 'package:lupin_mobile/app.dart';
import 'package:lupin_mobile/features/auth/domain/auth_bloc.dart';
import 'package:lupin_mobile/features/auth/domain/auth_event.dart';
import 'package:lupin_mobile/features/auth/domain/auth_state.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_bloc.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_event.dart';
import 'package:lupin_mobile/features/focus_mode/domain/focus_chat_state.dart';
import 'package:lupin_mobile/services/auth/server_context_service.dart';
import 'package:lupin_mobile/services/push/notification_tap_payload.dart';
import 'package:lupin_mobile/services/push/notification_tap_router.dart';
import 'package:lupin_mobile/services/websocket/websocket_service.dart';

class _MockAuthBloc  extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}
class _MockFocusBloc extends MockBloc<FocusChatEvent, FocusChatState> implements FocusChatBloc {}
class _MockWs        extends Mock implements WebSocketService {}
class _MockContext   extends Mock implements ServerContextService {}

/// Emits whatever the test sends and records what the app marks handled.
class _FakeRouter extends NotificationTapRouter {
  final StreamController<NotificationTapPayload> live = StreamController<NotificationTapPayload>.broadcast();
  final List<NotificationTapPayload> markedHandled = <NotificationTapPayload>[];

  @override
  Stream<NotificationTapPayload> get taps => live.stream;

  @override
  void markHandled( NotificationTapPayload payload ) => markedHandled.add( payload );
}

const MethodChannel _permissions = MethodChannel( 'flutter.baseflow.com/permissions/methods' );
const String _email  = 'rick@test.com';
const String _sender = 'claude.code@lupin-mobile.deepily.ai#a1b2c3d4';

void main() {
  setUpAll( () => registerFallbackValue( const FocusSenderSelected( _sender ) ) );

  late _FakeRouter                  router;
  late _MockFocusBloc               focus;
  late StreamController<AuthState>  auth;

  setUp( () {
    router = _FakeRouter();
    focus  = _MockFocusBloc();
    auth   = StreamController<AuthState>.broadcast();

    final authBloc = _MockAuthBloc();
    whenListen( authBloc, auth.stream, initialState: const AuthInitial() );
    final ws = _MockWs();
    when( () => ws.stream ).thenAnswer( ( _ ) => const Stream<dynamic>.empty() );
    when( () => ws.isConnected ).thenReturn( true );

    GetIt.instance
      ..registerSingleton<WebSocketService>( ws )
      ..registerSingleton<NotificationTapRouter>( router )
      ..registerSingleton<ServerContextService>( _MockContext() )
      ..registerSingleton<AuthBloc>( authBloc )
      ..registerSingleton<FocusChatBloc>( focus );
  } );

  tearDown( () async {
    await auth.close();
    await router.live.close();
    await GetIt.instance.reset();
  } );

  /// Mounts the app and signs in, which gives the live listener the email it needs.
  Future<void> pumpSignedIn( WidgetTester tester ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _permissions, ( call ) async => <int, int>{ for ( final p in call.arguments as List ) p as int: 1 } );
    addTearDown( () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler( _permissions, null ) );

    await tester.pumpWidget( const LupinMobileApp() );
    auth.add( const AuthAuthenticated( userId: 'u-1', email: _email, accessToken: 't' ) );
    // Moves on before the next frame, so the signed-in screen and all its services are never built.
    auth.add( const AuthLoading() );
    await tester.pump();
  }

  testWidgets( 'a live tap with a sender is revealed and marked handled', ( tester ) async {
    await pumpSignedIn( tester );
    const tap = NotificationTapPayload( notificationId: 'n-1', senderId: _sender );

    router.live.add( tap );
    await tester.pump();

    verify( () => focus.add( const FocusMessageRevealRequested(
      senderId: _sender, notificationId: 'n-1', userEmail: _email ) ) ).called( 1 );
    expect( router.markedHandled, [ tap ] );
  } );

  testWidgets( 'a live tap without a sender reveals nothing and stays unhandled', ( tester ) async {
    await pumpSignedIn( tester );

    router.live.add( const NotificationTapPayload( notificationId: 'n-2' ) );
    await tester.pump();

    verifyNever( () => focus.add( any( that: isA<FocusMessageRevealRequested>() ) ) );
    expect( router.markedHandled, isEmpty );
  } );
}
