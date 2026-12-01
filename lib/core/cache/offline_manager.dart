import 'dart:async';
import '../../services/network/network_connectivity_service.dart';

/// Whether the device is online, as read from [NetworkConnectivityService].
class OfflineManager {
  static OfflineManager? _instance;
  late final StreamSubscription<NetworkState> _networkSubscription;
  final StreamController<OfflineEvent> _eventController = StreamController<OfflineEvent>.broadcast();
  
  bool _isOnline = true;

  OfflineManager._() {
    _followNetwork();
  }

  /// Get singleton instance
  static Future<OfflineManager> getInstance() async {
    return _instance ??= OfflineManager._();
  }

  /// Follows [NetworkConnectivityService], the app's one source of connectivity.
  ///
  /// The current state is read first, because the stream does not replay it.
  void _followNetwork() {
    final network = NetworkConnectivityService();
    _isOnline            = _hasInterface( network.currentState );
    _networkSubscription = network.networkStateStream.listen( _onNetworkState );
  }

  /// Check if device is online
  bool get isOnline => _isOnline;

  /// Check if device is offline
  bool get isOffline => !_isOnline;

  /// Stream of offline events
  Stream<OfflineEvent> get events => _eventController.stream;

  /// Dispose resources
  void dispose() {
    _networkSubscription.cancel();
    _eventController.close();
  }

  // Private methods

  /// True unless the device has no network interface at all.
  ///
  /// A server that does not answer leaves the device online, so a request still tries it.
  bool _hasInterface( NetworkState state ) => state != NetworkState.disconnected;

  void _onNetworkState( NetworkState state ) {
    final online = _hasInterface( state );
    if ( online == _isOnline ) return;
    _isOnline = online;
    _eventController.add( OfflineStatusEvent( online ) );
  }
}

/// Base offline event
abstract class OfflineEvent {
  /// When the event was created.
  final DateTime timestamp = DateTime.now();
}

/// Offline status change event
class OfflineStatusEvent extends OfflineEvent {
  /// Whether the device is online.
  final bool isOnline;
  /// Creates the event.
  OfflineStatusEvent(this.isOnline);
}
