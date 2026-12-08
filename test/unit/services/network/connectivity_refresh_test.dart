import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/services/network/connectivity_refresh.dart';
import 'package:lupin_mobile/services/network/network_connectivity_service.dart';

class _FakeNetwork extends Fake implements NetworkConnectivityService {
  final StreamController<NetworkState> controller = StreamController<NetworkState>.broadcast( sync: true );

  @override
  NetworkState get currentState => NetworkState.disconnected;

  @override
  Stream<NetworkState> get networkStateStream => controller.stream;
}

class _Board extends Cubit<int> with ConnectivityRefresh<int> {
  _Board( this.connectivity ) : super( 0 );

  @override
  final NetworkConnectivityService connectivity;

  int restores = 0;

  @override
  void onNetworkRestored() => restores++;
}

// Row d7d47eb3, finding d-0be9c89e23: the task list and holding area share this error rule.
void main() {
  final opts = RequestOptions( path: '/api/tasks' );

  test( 'a cancelled fetch is not an error', () {
    expect( fetchErrorLine( DioException.requestCancelled( requestOptions: opts, reason: 'pane hidden' ) ), isNull );
  } );

  test( 'any other failure shows the transport message', () {
    expect( fetchErrorLine( DioException( requestOptions: opts, message: 'connection refused' ) ), 'connection refused' );
  } );

  test( 'a failure with no message shows "request failed"', () {
    expect( fetchErrorLine( DioException( requestOptions: opts ) ), 'request failed' );
  } );

  // Row 53aa5a30: a closed board must stop listening.
  test( 'close cancels the connectivity subscription', () async {
    final network = _FakeNetwork();
    final board   = _Board( network )..startConnectivityRefresh();
    network.controller.add( NetworkState.connected );
    expect( board.restores, 1 );
    expect( network.controller.hasListener, isTrue );

    await board.close();

    expect( network.controller.hasListener, isFalse );
    network.controller..add( NetworkState.disconnected )..add( NetworkState.connected );
    expect( board.restores, 1 );
    await network.controller.close();
  } );
}
