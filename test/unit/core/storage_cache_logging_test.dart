// StorageManager failure paths log through the
// app Logger. The five StorageManager file operations the log file destination
// itself calls must NOT log, or a failing disk would feed itself.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/core/logging/logger.dart';
import 'package:lupin_mobile/core/storage/storage_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Capture implements LogDestination {
  final List<LogEntry> entries = [];

  @override
  void write( LogEntry entry ) => entries.add( entry );

  @override
  Future<void> flush() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory       tmp;
  late StorageManager  storage;
  late _Capture        capture;

  Iterable<LogEntry> entriesFor( String tag ) => capture.entries.where( ( e ) => e.tag == tag );

  setUpAll( () async {
    tmp = await Directory.systemTemp.createTemp( "lupin_storage_logging_" );
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler( const MethodChannel( "plugins.flutter.io/path_provider" ), ( _ ) async => tmp.path );
    messenger.setMockMethodCallHandler( const MethodChannel( "dev.fluttercommunity.plus/connectivity" ), ( _ ) async => "wifi" );
    messenger.setMockStreamHandler(
      const EventChannel( "dev.fluttercommunity.plus/connectivity_status" ),
      MockStreamHandler.inline( onListen: ( _, __ ) {} ),
    );
    SharedPreferences.setMockInitialValues( {} );
    storage = await StorageManager.getInstance();
  } );

  tearDownAll( () async {
    if ( tmp.existsSync() ) await tmp.delete( recursive: true );
  } );

  setUp( () {
    Logger.resetForTesting();
    capture = _Capture();
    Logger.addDestination( capture );
  } );

  tearDown( Logger.resetForTesting );

  group( "StorageManager", () {
    test( "getJson on corrupt JSON: error entry, tag StorageManager, returns null", () async {
      await storage.setString( "bad_json", "alice@example.com private note {not json" );

      expect( storage.getJson( "bad_json" ), isNull );

      final found = entriesFor( "StorageManager" ).where( ( e ) => e.level == LogLevel.error );
      expect( found, hasLength( 1 ) );
      expect( found.single.message, "Error parsing JSON for key bad_json" );
      expect( found.single.stackTrace, isNotNull );
      expect( found.single.context!.metadata![ "key" ], "bad_json" );
      expect( found.single.error, startsWith( "FormatException" ) );
      expect( jsonEncode( found.single.toJson() ), isNot( contains( "alice@example.com" ) ), reason: "stored text stays out of the log" );
    } );

    test( "getJsonList on a JSON object: error entry, tag StorageManager, returns null", () async {
      await storage.setString( "not_a_list", "{\"email\": \"alice@example.com\"}" );

      expect( storage.getJsonList( "not_a_list" ), isNull );

      final found = entriesFor( "StorageManager" ).where( ( e ) => e.level == LogLevel.error );
      expect( found, hasLength( 1 ) );
      expect( found.single.message, "Error parsing JSON list for key not_a_list" );
      expect( found.single.stackTrace, isNotNull );
      expect( found.single.context!.metadata![ "key" ], "not_a_list" );
      expect( jsonEncode( found.single.toJson() ), isNot( contains( "alice@example.com" ) ) );
    } );

    test( "readFile on undecodable bytes: error entry, returns null", () async {
      await File( "${tmp.path}/binary.bin" ).writeAsBytes( [ 0xff, 0xfe, 0xfd ] );

      expect( await storage.readFile( "binary.bin" ), isNull );

      final found = entriesFor( "StorageManager" ).where( ( e ) => e.level == LogLevel.error );
      expect( found, hasLength( 1 ) );
      expect( found.single.message, "Failed to read file binary.bin" );
      expect( found.single.stackTrace, isNotNull );
      expect( found.single.context!.metadata![ "file" ], "binary.bin" );
      expect( found.single.error, "FileSystemException" );
    } );

    test( "writeFile into a missing directory: error entry, and the exception still reaches the caller", () async {
      await expectLater( storage.writeFile( "no/such/dir/out.txt", "x" ), throwsA( isA<FileSystemException>() ) );

      final found = entriesFor( "StorageManager" ).where( ( e ) => e.level == LogLevel.error );
      expect( found, hasLength( 1 ) );
      expect( found.single.message, "Failed to write file no/such/dir/out.txt" );
      expect( found.single.stackTrace, isNotNull );
      expect( found.single.context!.metadata![ "file" ], "no/such/dir/out.txt" );
    } );

    test( "appendToFile failure does not reach Logger (the log file destination calls it)", () async {
      await expectLater( storage.appendToFile( "no/such/dir/out.log", "x" ), throwsA( isA<FileSystemException>() ) );

      expect( entriesFor( "StorageManager" ), isEmpty );
    } );

    test( "renameFile failure does not reach Logger", () async {
      await Directory( "${tmp.path}/occupied" ).create();
      await File( "${tmp.path}/to_rename.txt" ).writeAsString( "x" );

      await expectLater( storage.renameFile( "to_rename.txt", "occupied" ), throwsA( isA<FileSystemException>() ) );

      expect( entriesFor( "StorageManager" ), isEmpty );
    } );
  } );
}
