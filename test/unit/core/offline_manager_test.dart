// Shows the offline defects of row 1463c708 as behavior.

import 'dart:async';

import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/core/cache/offline_manager.dart';
import 'package:lupin_mobile/core/settings/settings_service.dart';
import 'package:lupin_mobile/core/storage/storage_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../_helpers/drain_event_loop.dart';

class _FakeConnectivity extends ConnectivityPlatform {
  final StreamController<ConnectivityResult> changes = StreamController<ConnectivityResult>.broadcast();

  @override
  Future<ConnectivityResult> checkConnectivity() async => ConnectivityResult.wifi;

  @override
  Stream<ConnectivityResult> get onConnectivityChanged => changes.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final platform = _FakeConnectivity();

  late OfflineManager offline;

  setUpAll( () async {
    ConnectivityPlatform.instance = platform;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler( const MethodChannel( "plugins.flutter.io/path_provider" ), ( _ ) async => "/tmp" );
    SharedPreferences.setMockInitialValues( {} );
    await StorageManager.getInstance();
    await ( await StorageManager.getInstance() ).setBool( "offline_mode", false );
    offline = await OfflineManager.getInstance();
    await drainEventLoop();
  } );

  test( "offline mode switched in the settings reaches OfflineManager", () async {
    final settings = await SettingsService.getInstance();
    await settings.setOfflineMode( true );
    await drainEventLoop();
    expect( offline.isOffline, isTrue );
  } );

  test( "processQueuedRequests keeps a request it did not send", () async {
    await StorageManager.getInstance().then( ( s ) => s.setBool( "offline_mode", false ) );
    await offline.queueRequest( "GET_/x_", { "method": "GET", "path": "/x" } );
    await offline.processQueuedRequests();
    expect( offline.getQueuedRequests().map( ( r ) => r.key ), contains( "GET_/x_" ) );
  } );

  test( "a connectivity change on a fresh install raises nothing", () async {
    final storage = await StorageManager.getInstance();
    await storage.remove( "offline_mode" );
    final errors = <Object>[];
    await runZonedGuarded( () async {
      platform.changes.add( ConnectivityResult.mobile );
      await drainEventLoop();
    }, ( e, _ ) => errors.add( e ) );
    expect( errors, isEmpty );
  } );
}
