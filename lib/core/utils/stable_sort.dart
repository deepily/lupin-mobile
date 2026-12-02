/// Stable sorting by a timestamp, shared by the unplayed queue and the conversation screen.
library;

/// Returns [items] sorted by [at], earliest first, with equal instants kept in input order.
///
/// Dart's `List.sort` is not guaranteed stable. An index tiebreak makes it stable, so two items stamped in the
/// same second never swap between runs.
///
/// Ensures:
///   - returns a new list, growable unless [growable] is false; [items] is not mutated
///   - items with equal [at] values keep their original relative order
///   - [at] is called once per item
List<T> stableSortedBy<T>( List<T> items, DateTime Function( T ) at, { bool growable = true } ) {
  final keyed = [ for ( var i = 0; i < items.length; i++ ) ( item: items[ i ], at: at( items[ i ] ), index: i ) ];
  keyed.sort( ( a, b ) {
    final byTime = a.at.compareTo( b.at );
    return byTime != 0 ? byTime : a.index.compareTo( b.index );
  } );
  return [ for ( final k in keyed ) k.item ].toList( growable: growable );
}
