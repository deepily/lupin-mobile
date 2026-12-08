/// Which answer forecasts were drawn and opened, and the one report of each to the server.
library;

import '../../../core/logging/logger.dart';

/// Sends one seen report; [opened] is true for an opened forecast, false for a drawn one.
typedef PredictionSeenSender = Future<void> Function( String notificationId, bool opened );

/// Remembers which cards had their forecast opened and sends each seen report once per card.
///
/// A card is rebuilt or remounted as the list scrolls, so the open flag lives here, not in the widget.
/// A failed report is forgotten, so the next report for that card tries again.
///
/// Ensures:
///   - each of drawn and opened is sent at most once per notification id while the last call succeeded
///   - a card whose forecast was opened stays open, even when its report failed
///   - no method throws
class PredictionSeenTracker {
  final PredictionSeenSender _send;
  final Set<String>          _sent   = {};
  final Set<String>          _opened = {};

  /// Creates a tracker that reports through [_send].
  PredictionSeenTracker( this._send );

  /// True when the forecast of [notificationId] was opened earlier.
  bool isOpen( String notificationId ) => _opened.contains( notificationId );

  /// Reports that the forecast of [notificationId] was drawn on screen.
  Future<void> reportDrawn( String notificationId ) => _report( notificationId, false );

  /// Remembers and reports that the reader opened the forecast of [notificationId].
  Future<void> reportOpened( String notificationId ) {
    _opened.add( notificationId );
    return _report( notificationId, true );
  }

  Future<void> _report( String notificationId, bool opened ) async {
    if ( notificationId.isEmpty ) return;
    final key = "$notificationId|${opened ? "opened" : "drawn"}";
    if ( !_sent.add( key ) ) return;
    try {
      await _send( notificationId, opened );
    } catch ( e, st ) {
      _sent.remove( key );
      Logger.warning( "Prediction seen report failed; the next report retries", tag: "FORECAST", error: e, stackTrace: st );
    }
  }
}
