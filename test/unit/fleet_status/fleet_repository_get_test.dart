/// Pins the two throwing reads, fetchState and fetchSizeCap, that share FleetRepository._get.
///
/// Each read keeps its own failure prefix and carries the server's detail and status on a
/// non-2xx. It rethrows a cancellation unflattened and hands its cancel token to the request.
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/features/fleet_status/data/fleet_models.dart';
import 'package:lupin_mobile/features/fleet_status/data/fleet_repository.dart';

import '../_helpers/stub_dio.dart';

void main() {
  late StubAdapter     adapter;
  late FleetRepository repo;

  setUp( () {
    adapter = StubAdapter();
    repo    = FleetRepository( makeDio( adapter ) );
  } );

  final reads = <String, ( String, String, Future<Object?> Function( FleetRepository, CancelToken? ) )>{
    "fetchState"   : (
      FleetRepository.fleetStateEndpoint,
      "Fleet state unavailable",
      ( r, t ) => r.fetchState( cancelToken: t ),
    ),
    "fetchSizeCap" : (
      FleetRepository.fleetSizeCapEndpoint,
      "Fleet size cap unavailable",
      ( r, t ) => r.fetchSizeCap( cancelToken: t ),
    ),
  };

  for ( final entry in reads.entries ) {
    final name                  = entry.key;
    final ( path, prefix, call ) = entry.value;
    final key                   = "GET $path";

    group( "FleetRepository.$name", () {
      test( "a non-2xx throws FleetApiException with the server's detail and status", () async {
        adapter.handlers[ key ] = ( _ ) => jsonBody( { "detail": "arbiter says no" }, status: 503 );

        await expectLater(
          call( repo, null ),
          throwsA( isA<FleetApiException>()
              .having( ( e ) => e.message, "message", "arbiter says no" )
              .having( ( e ) => e.statusCode, "statusCode", 503 ) ),
        );
      } );

      test( "a non-2xx without a detail falls back to the status", () async {
        adapter.handlers[ key ] = ( _ ) => jsonBody( <String, Object?>{}, status: 500 );

        await expectLater(
          call( repo, null ),
          throwsA( isA<FleetApiException>().having( ( e ) => e.message, "message", "HTTP 500" ) ),
        );
      } );

      test( "a transport failure throws with the '$prefix' prefix and no status", () async {
        adapter.handlers[ key ] = ( options ) => throw DioException.connectionError(
          requestOptions : options,
          reason         : "no route to host",
        );

        await expectLater(
          call( repo, null ),
          throwsA( isA<FleetApiException>()
              .having( ( e ) => e.message, "message", startsWith( "$prefix: " ) )
              .having( ( e ) => e.statusCode, "statusCode", isNull ) ),
        );
      } );

      test( "a cancelled request rethrows the DioException unflattened", () async {
        adapter.handlers[ key ] = ( options ) => throw DioException.requestCancelled(
          requestOptions : options,
          reason         : null,
        );

        await expectLater(
          call( repo, CancelToken() ),
          throwsA( isA<DioException>().having( ( e ) => e.type, "type", DioExceptionType.cancel ) ),
        );
      } );

      test( "the cancel token reaches the request", () async {
        final token = CancelToken();
        adapter.handlers[ key ] = ( _ ) => jsonBody( <String, Object?>{} );

        await call( repo, token );

        expect( adapter.captured.single.cancelToken, same( token ) );
      } );
    } );
  }

  test( "fetchState parses a 2xx body into a FleetComposite", () async {
    adapter.handlers[ "GET ${ FleetRepository.fleetStateEndpoint }" ] =
        ( _ ) => jsonBody( { "status": "unreachable" } );

    final composite = await repo.fetchState();

    expect( composite, isA<FleetComposite>() );
    expect( composite.isUnreachable, isTrue );
  } );

  test( "fetchSizeCap returns the 2xx body as a map, and a non-map body as an empty map", () async {
    const key = "GET ${ FleetRepository.fleetSizeCapEndpoint }";
    adapter.handlers[ key ] = ( _ ) => jsonBody( { "cap": 4, "max": 8 } );
    expect( await repo.fetchSizeCap(), { "cap": 4, "max": 8 } );

    adapter.handlers[ key ] = ( _ ) => jsonBody( [ 1, 2 ] );
    expect( await repo.fetchSizeCap(), isEmpty );
  } );
}
