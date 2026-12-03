/// The server's forecast of how the user will answer a question, and its display text.
library;

import 'dart:convert';

import '../../../core/utils/json_fields.dart';

/// How often answering yes would have been right, as counts.
class AlwaysYesRate {
  /// Times yes was the answer.
  final int yes;

  /// Questions counted.
  final int n;

  /// Creates a rate of [yes] out of [n].
  const AlwaysYesRate( { required this.yes, required this.n } );
}

/// One notification's `prediction_hint`.
///
/// Only a ready hint carries a value and a confidence; every other state carries a reason.
class PredictionHint {
  /// One of ready, insufficient_evidence, below_threshold or unavailable.
  final String state;

  /// The similarity the forecast was found with, dot or cosine.
  final String? retrievalMetric;

  /// How sure the forecast is, from 0 to 1; null unless ready.
  final double? confidence;

  /// The forecast answer; null unless ready.
  final Object? predictedValue;

  /// A short note that goes with a yes or no forecast.
  final String? predictedQualifier;

  /// The name of the method that made the forecast.
  final String? strategy;

  /// The always-yes counts, on a yes/no question that has them.
  final AlwaysYesRate? alwaysYesRate;

  /// Creates a hint in [state].
  const PredictionHint( {
    required this.state,
    this.retrievalMetric,
    this.confidence,
    this.predictedValue,
    this.predictedQualifier,
    this.strategy,
    this.alwaysYesRate,
  } );

  /// Reads the wire map; a missing hint or state counts as insufficient evidence.
  ///
  /// Ensures:
  ///   - a null [json] gives a hint in state insufficient_evidence, as the web clients draw it
  factory PredictionHint.fromJson( Map<String, dynamic>? json ) {
    if ( json == null ) return const PredictionHint( state: "insufficient_evidence" );
    final rate = asOrNull<Map<String, dynamic>>( json[ "always_yes_rate" ] );
    final yes  = asOrNull<num>( rate?[ "yes" ] );
    final n    = asOrNull<num>( rate?[ "n" ] );
    return PredictionHint(
      state              : nonEmptyString( json[ "state" ] ) ?? "insufficient_evidence",
      retrievalMetric    : nonEmptyString( json[ "retrieval_metric" ] ),
      confidence         : asOrNull<num>( json[ "confidence" ] )?.toDouble(),
      predictedValue     : json[ "predicted_value" ],
      predictedQualifier : nonEmptyString( json[ "predicted_qualifier" ] ),
      strategy           : nonEmptyString( json[ "strategy" ] ),
      alwaysYesRate      : yes != null && n != null ? AlwaysYesRate( yes: yes.toInt(), n: n.toInt() ) : null,
    );
  }

  /// The text each state other than ready shows in place of a forecast.
  static const stateText = {
    "insufficient_evidence" : "Learning, no prediction yet",
    "below_threshold"       : "Forecast too uncertain to show",
    "unavailable"           : "Forecast unavailable",
  };

  /// True when the hint carries a forecast to show.
  bool get isReady => state == "ready";

  /// The headline: the forecast answer when ready, else the state's own text.
  ///
  /// A yes or no answer is capitalised, with its qualifier after it.
  /// Other strings show as they are, and other values as JSON.
  String headline( String? responseType ) {
    if ( !isReady ) return stateText[ state ] ?? "Forecast unavailable";
    final value = predictedValue;
    if ( responseType == "yes_no" && value is String && value.isNotEmpty ) {
      final shown = value[ 0 ].toUpperCase() + value.substring( 1 );
      return predictedQualifier == null ? shown : '$shown — "$predictedQualifier"';
    }
    return value is String ? value : jsonEncode( value );
  }

  /// The confidence and metric, such as "Confidence 87% (cosine similarity)".
  String? get confidenceLine {
    if ( !isReady ) return null;
    final pct = ( ( confidence ?? 0 ) * 100 ).round();
    return "Confidence $pct% (${retrievalMetric ?? "unknown"} similarity)";
  }

  /// The always-yes line, such as "Always yes would be right 52 of 59 times".
  String? get alwaysYesLine {
    final rate = alwaysYesRate;
    return rate == null ? null : "Always yes would be right ${rate.yes} of ${rate.n} times";
  }
}
