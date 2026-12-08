import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Runs an emulator test and saves each screenshot it takes as a PNG.
///
/// Screenshots land in `build/emulator-screenshots/<name>.png` on the host.
Future<void> main() => integrationDriver(
  onScreenshot: ( String name, List<int> bytes, [ Map<String, Object?>? args ] ) async {
    final file = File( "build/emulator-screenshots/$name.png" );
    file.parent.createSync( recursive: true );
    file.writeAsBytesSync( bytes );
    return true;
  },
);
