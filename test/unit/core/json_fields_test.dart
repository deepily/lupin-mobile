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

  group( 'stringList', () {
    test( 'stringifies each element', () {
      expect( stringList( [ 'a', 2 ] ), [ 'a', '2' ] );
    } );

    test( 'gives an empty list for anything that is not a list', () {
      expect( stringList( null ), isEmpty );
      expect( stringList( 'a' ), isEmpty );
    } );
  } );
}
