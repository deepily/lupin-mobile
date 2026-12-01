import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/services/artifacts/io_file_service.dart';

import '../../../helpers/fake_share_sheet.dart';

// Row 53aa5a30: the two static share helpers from row d7d47eb3.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeShareSheet sheet;

  setUp( () => sheet = FakeShareSheet()..install() );
  tearDown( () => sheet.uninstall() );

  test( 'shareText writes the text under the given name and shares that file', () async {
    await IoFileService.shareText( '# Report\nbody', 'job-1-report.md' );

    final path = '${sheet.dir.path}/job-1-report.md';
    expect( sheet.shared, [ [ path ] ] );
    expect( File( path ).readAsStringSync(), '# Report\nbody' );
  } );

  test( 'shareBytes writes the bytes under the given name and shares that file', () async {
    await IoFileService.shareBytes( [ 0, 1, 254, 255 ], 'deck.bin' );

    final path = '${sheet.dir.path}/deck.bin';
    expect( sheet.shared, [ [ path ] ] );
    expect( File( path ).readAsBytesSync(), [ 0, 1, 254, 255 ] );
  } );
}
