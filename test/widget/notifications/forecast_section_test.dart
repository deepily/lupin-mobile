import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:lupin_mobile/core/testing/test_keys.dart";
import "package:lupin_mobile/features/notifications/domain/prediction_seen_tracker.dart";
import "package:lupin_mobile/features/notifications/presentation/forecast_section.dart";

/// The forecast button starts closed, shows each state's text, and reports through a fake.
const _ready = <String, dynamic>{
  "state"            : "ready",
  "retrieval_metric" : "cosine",
  "confidence"       : 0.87,
  "predicted_value"  : "yes",
  "strategy"         : "nearest neighbours",
  "category"         : "approval",
  "always_yes_rate"  : { "yes": 52, "n": 59, "rate": 0.88 },
};

Finder _toggle( String id ) => find.byKey( Key( "${TestKeys.forecastTogglePrefix}$id" ) );
Finder _body( String id )   => find.byKey( Key( "${TestKeys.forecastBodyPrefix}$id" ) );

void main() {
  late List<( String, bool )>  calls;
  late PredictionSeenTracker   tracker;

  setUp( () {
    calls   = [];
    tracker = PredictionSeenTracker( ( id, opened ) async => calls.add( ( id, opened ) ) );
  } );

  Future<void> pump( WidgetTester tester, { String id = "n-1", Map<String, dynamic>? hint = _ready, String type = "yes_no", bool withTracker = true } ) =>
      tester.pumpWidget( MaterialApp( home: Scaffold( body: ForecastSection(
        key            : ValueKey( id ),
        notificationId : id,
        responseType   : type,
        hint           : hint,
        tracker        : withTracker ? tracker : null,
      ) ) ) );

  testWidgets( "it starts closed: the button shows and the forecast does not", ( tester ) async {
    await pump( tester );
    expect( find.text( "Show forecast" ), findsOneWidget );
    expect( _body( "n-1" ), findsNothing );
    expect( find.text( "Yes" ), findsNothing );
  } );

  testWidgets( "opened, a ready forecast shows value, confidence with metric, strategy and the always-yes counts", ( tester ) async {
    await pump( tester );
    await tester.tap( _toggle( "n-1" ) );
    await tester.pump();

    expect( find.text( "Hide forecast" ), findsOneWidget );
    expect( find.text( "Yes" ), findsOneWidget );
    expect( find.text( "Confidence 87% (cosine similarity)" ), findsOneWidget );
    expect( find.text( "nearest neighbours" ), findsOneWidget );
    expect( find.text( "Always yes would be right 52 of 59 times" ), findsOneWidget );
  } );

  for ( final entry in const {
    "insufficient_evidence" : "Learning, no prediction yet",
    "below_threshold"       : "Forecast too uncertain to show",
    "unavailable"           : "Forecast unavailable",
  }.entries ) {
    testWidgets( "opened, ${entry.key} shows its own text and no confidence", ( tester ) async {
      await pump( tester, hint: { "state": entry.key, "retrieval_metric": "dot", "strategy": "s", "category": "c" } );
      await tester.tap( _toggle( "n-1" ) );
      await tester.pump();

      expect( find.text( entry.value ), findsOneWidget );
      expect( find.textContaining( "Confidence" ), findsNothing );
      expect( find.text( "s" ), findsNothing, reason: "the strategy goes with a forecast only" );
    } );
  }

  testWidgets( "a drawn card reports rendered once, and a card never opened never reports opened", ( tester ) async {
    await pump( tester );
    await tester.pump();
    await pump( tester );
    expect( calls, [ ( "n-1", false ) ] );
  } );

  testWidgets( "the first opening reports opened once; closing and reopening send nothing more", ( tester ) async {
    await pump( tester );
    for ( var i = 0; i < 3; i++ ) {
      await tester.tap( _toggle( "n-1" ) );
      await tester.pump();
    }
    expect( calls, [ ( "n-1", false ), ( "n-1", true ) ] );
  } );

  testWidgets( "an opened forecast stays open when the same card is drawn again", ( tester ) async {
    await pump( tester );
    await tester.tap( _toggle( "n-1" ) );
    await tester.pump();

    await tester.pumpWidget( const SizedBox() );        // the card scrolls away
    await pump( tester );                                // and comes back
    expect( _body( "n-1" ), findsOneWidget );
  } );

  testWidgets( "a new card starts closed even after another card was opened", ( tester ) async {
    await pump( tester );
    await tester.tap( _toggle( "n-1" ) );
    await tester.pump();

    await pump( tester, id: "n-2" );
    expect( _body( "n-2" ), findsNothing );
    expect( find.text( "Show forecast" ), findsOneWidget );
  } );

  testWidgets( "a slot reused for another card starts closed and reports that card drawn", ( tester ) async {
    Widget section( String id ) => MaterialApp( home: Scaffold( body: ForecastSection(
      notificationId: id, responseType: "yes_no", hint: _ready, tracker: tracker ) ) );
    await tester.pumpWidget( section( "n-1" ) );
    await tester.tap( _toggle( "n-1" ) );
    await tester.pump();

    await tester.pumpWidget( section( "n-2" ) );
    expect( _body( "n-2" ), findsNothing );
    expect( calls.last, ( "n-2", false ) );
  } );

  testWidgets( "a missing hint reads as learning and reports nothing drawn", ( tester ) async {
    await pump( tester, hint: null );
    await tester.tap( _toggle( "n-1" ) );
    await tester.pump();
    expect( find.text( "Learning, no prediction yet" ), findsOneWidget );
    expect( calls, [ ( "n-1", true ) ] );
  } );

  testWidgets( "without a tracker it still opens and closes", ( tester ) async {
    await pump( tester, withTracker: false );
    await tester.tap( _toggle( "n-1" ) );
    await tester.pump();
    expect( _body( "n-1" ), findsOneWidget );
    await tester.tap( _toggle( "n-1" ) );
    await tester.pump();
    expect( _body( "n-1" ), findsNothing );
  } );
}
