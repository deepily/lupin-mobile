// CacheStats carries a caller's own figures in `extras`.

import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/core/cache/cache_manager.dart';
import 'package:lupin_mobile/core/cache/cache_policy.dart';

void main() {
  group( "CacheStats.withExtras", () {
    test( "keeps the base figures and merges extras into toJson", () {
      const base  = CacheStats( itemCount: 3, totalSizeBytes: 9, expiredCount: 1, hitRate: 0.5, policy: CachePolicy.defaultPolicy );
      final extra = base.withExtras( { "a": 1 } ).withExtras( { "b": 2 } );

      expect( extra.itemCount, 3 );
      expect( extra.toJson()[ "a" ], 1 );
      expect( extra.toJson()[ "b" ], 2 );
      expect( base.toJson().containsKey( "a" ), isFalse );
    } );

    test( "an extras key that matches a standard key does not overwrite it", () {
      const base  = CacheStats( itemCount: 3, totalSizeBytes: 9, expiredCount: 1, hitRate: 0.5, policy: CachePolicy.defaultPolicy );
      final json  = base.withExtras( { "item_count": 99, "extra": 1 } ).toJson();

      expect( json[ "item_count" ], 3 );
      expect( json[ "extra" ], 1 );
    } );
  } );
}
