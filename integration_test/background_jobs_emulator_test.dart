import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:lupin_mobile/app.dart';
import 'package:lupin_mobile/core/app_initialization.dart';
import 'package:lupin_mobile/core/testing/test_keys.dart';

/// Signs in on the emulator, opens Background Jobs, expands a job and saves a screenshot.
///
/// The app talks to the real dev server at `10.0.2.2:7999`, the emulator's name for the host.
/// Run it with `src/scripts/run-emulator-tests.sh`, which passes the test account in as
/// `LOGIN_EMAIL` and `LOGIN_PASSWORD` defines and saves the screenshot under
/// `build/emulator-screenshots/`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email    = String.fromEnvironment( "LOGIN_EMAIL" );
  const password = String.fromEnvironment( "LOGIN_PASSWORD" );

  testWidgets( "sign in, open Background Jobs, expand a job, screenshot", ( tester ) async {
    expect( email.isNotEmpty && password.isNotEmpty, isTrue,
        reason: "pass LOGIN_EMAIL and LOGIN_PASSWORD with --dart-define" );

    await AppInitialization.initialize(
      enableDebugLogging  : true,
      enableFileLogging   : false,
      enableRemoteLogging : false,
    );
    await tester.pumpWidget( const LupinMobileApp() );

    // A fresh install lands on the login screen; a kept session skips straight to Focus.
    final drawerButton = find.byKey( const Key( TestKeys.focusDrawerButton ) );
    final emailField   = find.byKey( const Key( TestKeys.loginEmailField ) );
    await _pumpUntil( tester, find.byWidgetPredicate(
      ( w ) => w.key == const Key( TestKeys.loginEmailField ) || w.key == const Key( TestKeys.focusDrawerButton ),
    ) );
    if ( emailField.evaluate().isNotEmpty ) {
      await tester.enterText( emailField, email );
      await tester.enterText( find.byKey( const Key( TestKeys.loginPasswordField ) ), password );
      await tester.tap( find.byKey( const Key( TestKeys.loginSubmitButton ) ) );
    }
    await _pumpUntil( tester, drawerButton, timeout: const Duration( seconds: 60 ) );

    await tester.tap( drawerButton );
    final entry = find.byKey( const Key( "${ TestKeys.focusDrawerEntryPrefix }Background Jobs" ) );
    await _pumpUntil( tester, entry );
    await tester.tap( entry );

    // The count appears once the first read has landed, so rows are on screen.
    await _pumpUntil( tester, find.byKey( const Key( TestKeys.backgroundJobsCount ) ),
        timeout: const Duration( seconds: 60 ) );
    final tiles = find.byWidgetPredicate( ( w ) => _keyStarts( w, TestKeys.backgroundJobsTilePrefix ) );
    expect( tiles, findsWidgets );
    final firstKey = ( tiles.evaluate().first.widget.key! as ValueKey<String> ).value;
    final jobKey   = firstKey.substring( TestKeys.backgroundJobsTilePrefix.length );

    await tester.tap( tiles.first );
    await _pumpUntil( tester, find.byKey( Key( "${ TestKeys.backgroundJobsDetailPrefix }$jobKey" ) ) );
    await tester.pump( const Duration( milliseconds: 500 ) );

    await binding.convertFlutterSurfaceToImage();
    await tester.pump();
    await binding.takeScreenshot( "background-jobs-expanded" );
  } );
}

// Whether [w] has a string key that starts with [prefix].
bool _keyStarts( Widget w, String prefix ) {
  final key = w.key;
  return key is ValueKey<String> && key.value.startsWith( prefix );
}

// Pumps frames until [finder] finds a widget, failing after [timeout].
//
// The app polls and animates, so pumpAndSettle would never return.
Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration( seconds: 30 ),
} ) async {
  final deadline = DateTime.now().add( timeout );
  while ( DateTime.now().isBefore( deadline ) ) {
    await tester.pump( const Duration( milliseconds: 250 ) );
    if ( finder.evaluate().isNotEmpty ) return;
  }
  throw TestFailure( "timed out after ${ timeout.inSeconds } s waiting for $finder" );
}
