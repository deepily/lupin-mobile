import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/core/utils/json_fields.dart';

void main() {
  group( 'asOrNull', () {
    test( 'passes a value of the type and drops any other', () {
      expect( asOrNull<String>( 'a' ), 'a' );
      expect( asOrNull<String>( 1 ), isNull );
      expect( asOrNull<bool>( null ), isNull );
    } );
  } );

  group( 'nonEmptyString', () {
    test( 'passes a non-empty string and drops an empty string, another type or null', () {
      expect( nonEmptyString( 'a' ), 'a' );
      expect( nonEmptyString( '' ), isNull );
      expect( nonEmptyString( 1 ), isNull );
      expect( nonEmptyString( null ), isNull );
    } );
  } );

  group( 'stringList', () {
    test( 'stringifies each element', () {
      expect( stringList( [ 'a', 2 ] ), [ 'a', '2' ] );
    } );

    test( 'gives an empty list for anything that is not a list', () {
      expect( stringList( null ), isEmpty );
      expect( stringList( 'a' ), isEmpty );
    } );
  } );

  group( 'parseDateTime', () {
    test( 'parses a timestamp string, keeping its zone', () {
      expect( parseDateTime( '2026-01-02T03:04:05Z' ), DateTime.utc( 2026, 1, 2, 3, 4, 5 ) );
    } );

    test( 'converts to local time when asked', () {
      expect( parseDateTime( '2026-01-02T03:04:05Z', toLocal: true )!.isUtc, isFalse );
    } );

    test( 'gives null for a malformed, empty, absent or non-string value', () {
      expect( parseDateTime( 'soon' ), isNull );
      expect( parseDateTime( '' ), isNull );
      expect( parseDateTime( null, toLocal: true ), isNull );
      expect( parseDateTime( 20260102 ), isNull );
    } );
  } );

  group( 'fastApiDetail', () {
    test( 'returns the detail field as the server sent it', () {
      expect( fastApiDetail( { 'detail': 'no' } ), 'no' );
      expect( fastApiDetail( { 'detail': [ 1 ] } ), [ 1 ] );
    } );

    test( 'gives null for a body without the field or one that is not a map', () {
      expect( fastApiDetail( <String, dynamic>{} ), isNull );
      expect( fastApiDetail( 'detail' ), isNull );
      expect( fastApiDetail( null ), isNull );
    } );
  } );
}
