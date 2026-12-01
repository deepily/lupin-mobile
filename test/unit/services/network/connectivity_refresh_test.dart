import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lupin_mobile/services/network/connectivity_refresh.dart';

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
}
