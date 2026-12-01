// OfflineManager takes connectivity from NetworkConnectivityService alone, and the app holds no second offline
// switch and no queue of unsent requests (row 1463c708).

import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/core/cache/offline_manager.dart';
import 'package:lupin_mobile/services/network/cached_http_service.dart';
import 'package:lupin_mobile/services/network/network_connectivity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../_helpers/drain_event_loop.dart';
import '../../_helpers/source_text.dart';

class _FakeConnectivity extends ConnectivityPlatform {
  final StreamController<ConnectivityResult> changes = StreamController<ConnectivityResult>.broadcast();

  @override
  Future<ConnectivityResult> checkConnectivity() async => ConnectivityResult.none;

  @override
  Stream<ConnectivityResult> get onConnectivityChanged => changes.stream;
}

class _CountingAdapter implements HttpClientAdapter {
  int sent = 0;

  @override
  Future<ResponseBody> fetch( RequestOptions o, Stream<List<int>>? s, Future<void>? c ) async {
    sent++;
    return ResponseBody.fromString( "{}", 200 );
  }

  @override
  void close( { bool force = false } ) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final platform = _FakeConnectivity();

  late Directory      tmp;
  late OfflineManager offline;
  var serverAnswers = true;

  Future<void> change( ConnectivityResult result ) async {
    platform.changes.add( result );
    await drainEventLoop();
  }

  setUpAll( () async {
    tmp = await Directory.systemTemp.createTemp( "lupin_offline_manager_" );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler( const MethodChannel( "plugins.flutter.io/path_provider" ), ( _ ) async => tmp.path );
    ConnectivityPlatform.instance = platform;
    SharedPreferences.setMockInitialValues( {} );
    final network = NetworkConnectivityService()
      ..internetProbe = ( () async => serverAnswers )
      ..pauseMonitoring();
    await network.initialize();
    offline = await OfflineManager.getInstance();
    await drainEventLoop();
  } );

  tearDownAll( () async {
    if ( tmp.existsSync() ) await tmp.delete( recursive: true );
  } );

  setUp( () async {
    serverAnswers = true;
    await change( ConnectivityResult.none );
  } );

  test( "it starts from the state the connectivity service already holds", () {
    expect( offline.isOffline, isTrue );
  } );

  test( "it follows the connectivity service, with one event per edge", () async {
    final seen = <bool>[];
    final sub  = offline.events.where( ( e ) => e is OfflineStatusEvent ).listen( ( e ) => seen.add( ( e as OfflineStatusEvent ).isOnline ) );

    await change( ConnectivityResult.wifi );
    expect( offline.isOnline, isTrue );
    await change( ConnectivityResult.mobile );
    await change( ConnectivityResult.none );
    expect( offline.isOffline, isTrue );

    expect( seen, [ true, false ] );
    await sub.cancel();
  } );

  test( "a server that does not answer leaves the device online", () async {
    serverAnswers = false;
    await change( ConnectivityResult.wifi );

    expect( NetworkConnectivityService().currentState, NetworkState.limited );
    expect( offline.isOnline, isTrue );
  } );

  test( "an offline POST fails, sends nothing and keeps nothing for later", () async {
    final adapter = _CountingAdapter();
    final service = CachedHttpService( Dio()..httpClientAdapter = adapter );
    await drainEventLoop(); // the constructor starts an unawaited initialize

    await expectLater(
      service.post<dynamic>( "/x", data: { "k": 1 } ),
      throwsA( isA<DioException>().having( ( e ) => e.type, "type", DioExceptionType.connectionError ) ),
    );
    await change( ConnectivityResult.wifi );

    expect( adapter.sent, 0 );
    final prefs = await SharedPreferences.getInstance();
    expect( prefs.getKeys().where( ( k ) => k.contains( "offline" ) ), isEmpty );
  } );

  test( "lib holds no second offline switch, no request queue and no second connectivity listener", () {
    final files = Directory( "lib" ).listSync( recursive: true ).whereType<File>().where( ( f ) => f.path.endsWith( ".dart" ) );
    for ( final file in files ) {
      final code = stripComments( file.readAsStringSync() );
      for ( final gone in [ "offline_mode", "offline_queue", "queueRequest", "processQueuedRequests" ] ) {
        expect( code, isNot( contains( gone ) ), reason: file.path );
      }
    }
    expect( stripComments( File( "lib/core/cache/offline_manager.dart" ).readAsStringSync() ), isNot( contains( "connectivity_plus" ) ) );
  } );
}
