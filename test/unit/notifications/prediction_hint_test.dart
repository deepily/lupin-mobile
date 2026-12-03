import "package:flutter_test/flutter_test.dart";
import "package:lupin_mobile/features/notifications/data/prediction_hint.dart";

/// The forecast payload as the server sends it, and the text each state shows.
void main() {
  group( "each state shows its own text", () {
    test( "insufficient evidence", () {
      final hint = PredictionHint.fromJson( { "state": "insufficient_evidence", "retrieval_metric": "dot" } );
      expect( hint.headline( "yes_no" ), "Learning, no prediction yet" );
      expect( hint.confidenceLine, isNull );
    } );

    test( "below threshold", () {
      final hint = PredictionHint.fromJson( { "state": "below_threshold", "retrieval_metric": "dot" } );
      expect( hint.headline( "yes_no" ), "Forecast too uncertain to show" );
    } );

    test( "unavailable, and an unknown state reads the same", () {
      expect( PredictionHint.fromJson( { "state": "unavailable" } ).headline( null ), "Forecast unavailable" );
      expect( PredictionHint.fromJson( { "state": "something_new" } ).headline( null ), "Forecast unavailable" );
    } );

    test( "a missing hint reads as learning, as on the web", () {
      final hint = PredictionHint.fromJson( null );
      expect( hint.state, "insufficient_evidence" );
      expect( hint.headline( "yes_no" ), "Learning, no prediction yet" );
    } );

    test( "ready shows the forecast with its confidence and metric", () {
      final hint = PredictionHint.fromJson( {
        "state"            : "ready",
        "retrieval_metric" : "cosine",
        "confidence"       : 0.874,
        "predicted_value"  : "yes",
        "strategy"         : "nearest neighbours",
        "category"         : "approval",
      } );
      expect( hint.headline( "yes_no" ), "Yes" );
      expect( hint.confidenceLine, "Confidence 87% (cosine similarity)" );
      expect( hint.strategy, "nearest neighbours" );
    } );
  } );

  test( "a yes or no forecast carries its qualifier after it", () {
    final hint = PredictionHint.fromJson( {
      "state": "ready", "retrieval_metric": "dot", "confidence": 0.9,
      "predicted_value": "no", "predicted_qualifier": "not before Friday",
    } );
    expect( hint.headline( "yes_no" ), 'No — "not before Friday"' );
  } );

  test( "other answers show as they are, and a map shows as JSON", () {
    final text = PredictionHint.fromJson( { "state": "ready", "predicted_value": "blue" } );
    final map  = PredictionHint.fromJson( { "state": "ready", "predicted_value": { "Colour": "blue" } } );
    expect( text.headline( "multiple_choice" ), "blue" );
    expect( map.headline( "open_ended_batch" ), '{"Colour":"blue"}' );
  } );

  test( "the always-yes rate reads as counts, in any state", () {
    final hint = PredictionHint.fromJson( {
      "state": "below_threshold", "retrieval_metric": "dot",
      "always_yes_rate": { "yes": 52, "n": 59, "rate": 0.88 },
    } );
    expect( hint.alwaysYesLine, "Always yes would be right 52 of 59 times" );
    expect( PredictionHint.fromJson( { "state": "ready" } ).alwaysYesLine, isNull );
  } );
}
