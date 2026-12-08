import "package:flutter_test/flutter_test.dart";
import "package:lupin_mobile/core/logging/logger.dart";
import "package:lupin_mobile/features/notifications/domain/prediction_seen_tracker.dart";

/// Seen reports go once per card each, a failure is retried, and nothing throws.
void main() {
  late List<( String, bool )> calls;
  late bool                   failing;
  late PredictionSeenTracker  tracker;

  setUp( () {
    Logger.resetForTesting();
    calls   = [];
    failing = false;
    tracker = PredictionSeenTracker( ( id, opened ) async {
      calls.add( ( id, opened ) );
      if ( failing ) throw Exception( "server down" );
    } );
  } );

  tearDown( Logger.resetForTesting );

  test( "the drawn report goes once per card", () async {
    await tracker.reportDrawn( "n-1" );
    await tracker.reportDrawn( "n-1" );
    await tracker.reportDrawn( "n-2" );
    expect( calls, [ ( "n-1", false ), ( "n-2", false ) ] );
  } );

  test( "the opened report goes once, and the card is remembered as open", () async {
    expect( tracker.isOpen( "n-1" ), isFalse );
    await tracker.reportOpened( "n-1" );
    await tracker.reportOpened( "n-1" );
    expect( calls, [ ( "n-1", true ) ] );
    expect( tracker.isOpen( "n-1" ), isTrue );
    expect( tracker.isOpen( "n-2" ), isFalse );
  } );

  test( "a failed report does not throw, keeps the card open, and the next report retries", () async {
    failing = true;
    await tracker.reportOpened( "n-1" );
    expect( tracker.isOpen( "n-1" ), isTrue );

    failing = false;
    await tracker.reportOpened( "n-1" );
    await tracker.reportOpened( "n-1" );
    expect( calls, [ ( "n-1", true ), ( "n-1", true ) ] );
  } );

  test( "an empty id sends nothing", () async {
    await tracker.reportDrawn( "" );
    expect( calls, isEmpty );
  } );
}
