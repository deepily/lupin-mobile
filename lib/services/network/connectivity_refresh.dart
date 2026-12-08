import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'network_connectivity_service.dart';

/// Refetches a board when the network comes back, for the task list and holding area blocs.
///
/// The bloc names its service and says what a restored network does.
/// The mixin owns the subscription, the edge rule ([shouldRetryOnNetworkEdge]) and the cancel on close.
mixin ConnectivityRefresh<S> on BlocBase<S> {
  StreamSubscription<NetworkState>? _connectivitySub;

  /// The state the last edge was judged against.
  ///
  /// It is seeded from the service when [startConnectivityRefresh] first runs.
  NetworkState _previousNetworkState = NetworkState.unknown;

  /// The connectivity service whose stream drives the refetch.
  NetworkConnectivityService get connectivity;

  /// Runs once for each edge to a usable network, usually a retry and then a refetch.
  void onNetworkRestored();

  /// Starts listening for the network coming back; a second call does nothing.
  ///
  /// Restored means `connected` or `limited`. Firing on every state change would also
  /// refetch on the way down, into a connection that just failed.
  void startConnectivityRefresh() {
    // A pane opens after the service has settled, so its first edge is judged against the state it opened in.
    if ( _connectivitySub == null ) _previousNetworkState = connectivity.currentState;
    _connectivitySub ??= connectivity.networkStateStream.listen( ( state ) {
      final previous        = _previousNetworkState;
      _previousNetworkState = state;
      if ( shouldRetryOnNetworkEdge( previous, state ) ) onNetworkRestored();
    } );
  }

  @override
  Future<void> close() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    return super.close();
  }
}

/// The error line for a failed board fetch, or null for a cancelled one.
///
/// A cancelled poll is the lifecycle rule working, not an error to paint.
/// Showing "request cancelled" on every exit would train users to ignore the error line.
///
/// Ensures:
///   - a cancelled request returns null
///   - any other failure returns the transport message, or "request failed" when it has none
String? fetchErrorLine( DioException e ) =>
    CancelToken.isCancel( e ) ? null : ( e.message ?? 'request failed' );
