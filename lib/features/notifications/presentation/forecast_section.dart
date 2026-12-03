/// The answer forecast on a card that needs an answer, closed until the reader opens it.
library;

import 'package:flutter/material.dart';

import '../../../core/testing/test_keys.dart';
import '../data/prediction_hint.dart';
import '../domain/prediction_seen_tracker.dart';

/// A "Show forecast" button that opens the server's forecast of the answer.
///
/// It only displays: it never selects an option, edits a draft, submits or schedules an answer.
/// It mirrors the web clients' forecast box.
///
/// Requires:
///   - [notificationId] is the id of the card's notification
///
/// Ensures:
///   - it starts closed, unless [tracker] says this card's forecast was opened earlier
///   - when [hint] is non-null, the drawn report is sent through [tracker] once per card
///   - the first opening sends the opened report; closing sends nothing
class ForecastSection extends StatefulWidget {
  /// The notification the forecast belongs to.
  final String notificationId;

  /// The notification's response type, which decides how a yes or no forecast reads.
  final String? responseType;

  /// The raw `prediction_hint`; null shows the learning text.
  final Map<String, dynamic>? hint;

  /// Remembers opened forecasts and sends the seen reports; null keeps both local.
  final PredictionSeenTracker? tracker;

  /// Creates the forecast section of one card.
  const ForecastSection( {
    super.key,
    required this.notificationId,
    required this.responseType,
    required this.hint,
    required this.tracker,
  } );

  @override
  State<ForecastSection> createState() => _ForecastSectionState();
}

class _ForecastSectionState extends State<ForecastSection> {
  late bool _open = widget.tracker?.isOpen( widget.notificationId ) ?? false;

  @override
  void initState() {
    super.initState();
    if ( widget.hint != null ) widget.tracker?.reportDrawn( widget.notificationId );
  }

  @override
  void didUpdateWidget( ForecastSection old ) {
    super.didUpdateWidget( old );
    // A slot reused for another card starts that card closed, unless it was opened before.
    if ( old.notificationId == widget.notificationId ) return;
    _open = widget.tracker?.isOpen( widget.notificationId ) ?? false;
    if ( widget.hint != null ) widget.tracker?.reportDrawn( widget.notificationId );
  }

  void _toggle() {
    setState( () => _open = !_open );
    if ( _open ) widget.tracker?.reportOpened( widget.notificationId );
  }

  @override
  Widget build( BuildContext context ) {
    final theme = Theme.of( context );
    final small = theme.textTheme.bodySmall;
    return Column(
      mainAxisSize       : MainAxisSize.min,
      crossAxisAlignment : CrossAxisAlignment.start,
      children           : [
        TextButton.icon(
          key       : Key( '${TestKeys.forecastTogglePrefix}${widget.notificationId}' ),
          style     : TextButton.styleFrom( visualDensity: VisualDensity.compact, padding: EdgeInsets.zero ),
          icon      : Icon( _open ? Icons.expand_less : Icons.expand_more, size: 16 ),
          label     : Text( _open ? "Hide forecast" : "Show forecast" ),
          onPressed : _toggle,
        ),
        if ( _open ) _body( PredictionHint.fromJson( widget.hint ), small ),
      ],
    );
  }

  Widget _body( PredictionHint hint, TextStyle? small ) {
    final lines = [
      hint.confidenceLine,
      if ( hint.isReady ) hint.strategy,
      hint.alwaysYesLine,
    ].whereType<String>();
    return Column(
      key                : Key( '${TestKeys.forecastBodyPrefix}${widget.notificationId}' ),
      mainAxisSize       : MainAxisSize.min,
      crossAxisAlignment : CrossAxisAlignment.start,
      children           : [
        Text( hint.headline( widget.responseType ) ),
        for ( final line in lines ) Text( line, style: small ),
      ],
    );
  }
}
