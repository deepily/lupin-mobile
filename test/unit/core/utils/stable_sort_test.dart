import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/core/utils/stable_sort.dart';

void main() {
  final t0 = DateTime.utc( 2026, 12, 2, 10 );
  DateTime at( ( String, int ) e ) => t0.add( Duration( seconds: e.$2 ) );

  test( 'sorts earliest first', () {
    final out = stableSortedBy( [ ( 'c', 3 ), ( 'a', 1 ), ( 'b', 2 ) ], at );
    expect( out.map( ( e ) => e.$1 ), [ 'a', 'b', 'c' ] );
  } );

  test( 'equal instants keep their input order, across many ties', () {
    // Enough ties that an unstable sort would reorder some of them.
    final items = [ for ( var i = 0; i < 200; i++ ) ( 'i$i', i % 3 ) ];
    final out   = stableSortedBy( items, at );
    for ( final key in [ 0, 1, 2 ] ) {
      final inGroup = out.where( ( e ) => e.$2 == key ).map( ( e ) => int.parse( e.$1.substring( 1 ) ) ).toList();
      expect( inGroup, [ ...inGroup ]..sort(), reason: 'group $key kept input order' );
    }
    expect( out.map( ( e ) => e.$2 ).toList(), [ ...out.map( ( e ) => e.$2 ) ]..sort() );
  } );

  test( 'does not mutate the input and honours growable', () {
    final items = [ ( 'b', 2 ), ( 'a', 1 ) ];
    final out   = stableSortedBy( items, at );
    expect( items.map( ( e ) => e.$1 ), [ 'b', 'a' ] );
    out.add( ( 'z', 9 ) );   // growable by default
    final fixed = stableSortedBy( items, at, growable: false );
    expect( () => fixed.add( ( 'z', 9 ) ), throwsUnsupportedError );
  } );

  test( 'calls the key function once per item', () {
    var calls = 0;
    stableSortedBy( [ ( 'a', 1 ), ( 'b', 1 ), ( 'c', 0 ) ], ( e ) { calls++; return at( e ); } );
    expect( calls, 3 );
  } );

  test( 'empty input gives an empty list', () {
    expect( stableSortedBy( <( String, int )>[], at ), isEmpty );
  } );
}
