import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stands in for the OS share sheet and the temporary folder, at the two platform channels.
///
/// The real `IoFileService` and `share_plus` code run above it, so a test sees the file the sheet
/// would have received.
class FakeShareSheet {
  static const MethodChannel _share        = MethodChannel( 'dev.fluttercommunity.plus/share' );
  static const MethodChannel _pathProvider = MethodChannel( 'plugins.flutter.io/path_provider' );

  /// The temporary folder the app writes into.
  final Directory dir = Directory.systemTemp.createTempSync( 'share_sheet' );

  /// The file paths of each share sheet opened, oldest first.
  final List<List<String>> shared = <List<String>>[];

  /// When set, opening the sheet fails with this message.
  String? failWith;

  /// Starts answering both channels.
  void install() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler( _pathProvider, ( _ ) async => dir.path );
    messenger.setMockMethodCallHandler( _share, ( call ) async {
      if ( failWith != null ) throw PlatformException( code: 'share', message: failWith );
      shared.add( List<String>.from( ( call.arguments as Map )[ 'paths' ] as List ) );
      return 'ok';
    } );
  }

  /// Stops answering and deletes the folder.
  void uninstall() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler( _pathProvider, null );
    messenger.setMockMethodCallHandler( _share, null );
    dir.deleteSync( recursive: true );
  }
}
