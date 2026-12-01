// NetworkConnectivityService is the app's one connectivity listener, and the app holds no second offline switch
// and no queue of unsent requests (row 1463c708).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import '../../../_helpers/source_text.dart';

void main() {
  test( "lib holds no second offline switch, no request queue and no second connectivity listener", () {
    final files     = Directory( "lib" ).listSync( recursive: true ).whereType<File>().where( ( f ) => f.path.endsWith( ".dart" ) );
    final listeners = <String>[];
    for ( final file in files ) {
      final code = stripComments( file.readAsStringSync() );
      for ( final gone in [ "offline_mode", "offline_queue", "queueRequest", "processQueuedRequests" ] ) {
        expect( code, isNot( contains( gone ) ), reason: file.path );
      }
      if ( code.contains( "onConnectivityChanged" ) ) listeners.add( file.path );
    }
    expect( listeners, [ "lib/services/network/network_connectivity_service.dart" ] );
  } );
}
