/// Pins refreshRacingOtherWriter, the one copy of the 401 race rule.
///
/// AuthInterceptor and the FCM wake's exchangeRefreshAndPersist both call it.
///
/// The rule: on a 401, re-read the stored refresh token; retry exactly once, and only
/// when the store now holds a different token. Everything else rethrows.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lupin_mobile/services/auth/auth_repository.dart';

import '../_helpers/stub_dio.dart';

Map<String, dynamic> envelope( String access, String refresh ) => {
  "message" : "Token refreshed",
  "tokens"  : { "access_token": access, "refresh_token": refresh, "token_type": "bearer" },
};

void main() {
  late List<Object?> presented;
  late int           storeReads;

  /// A repository whose /auth/refresh answers [statusFor] the presented token.
  AuthRepository repoWhere( int Function( Object? token ) statusFor ) {
    presented = [];
    return AuthRepository( makeDio( StubAdapter( {
      "POST /auth/refresh": ( o ) {
        final tok = ( o.data as Map )[ "refresh_token" ];
        presented.add( tok );
        final status = statusFor( tok );
        return status == 200
            ? jsonBody( envelope( "access-for-$tok", "refresh-after-$tok" ) )
            : jsonBody( { "detail": "refused" }, status: status );
      },
    } ) ) );
  }

  Future<String?> Function() storeHolding( String? token ) {
    storeReads = 0;
    return () async {
      storeReads++;
      return token;
    };
  }

  test( "a 200 returns the tokens without reading the store", () async {
    final repo = repoWhere( ( _ ) => 200 );

    final tokens = await refreshRacingOtherWriter( repo, "mine", storeHolding( "other" ) );

    expect( tokens.accessToken, "access-for-mine" );
    expect( tokens.refreshToken, "refresh-after-mine" );
    expect( presented, [ "mine" ] );
    expect( storeReads, 0 );
  } );

  test( "a 401 with a different token now stored retries once with that token", () async {
    final repo = repoWhere( ( t ) => t == "mine" ? 401 : 200 );

    final tokens = await refreshRacingOtherWriter( repo, "mine", storeHolding( "winner" ) );

    expect( tokens.accessToken, "access-for-winner" );
    expect( presented, [ "mine", "winner" ] );
    expect( storeReads, 1 );
  } );

  test( "a 401 with the same token still stored rethrows without a retry", () async {
    final repo = repoWhere( ( _ ) => 401 );

    await expectLater(
      refreshRacingOtherWriter( repo, "mine", storeHolding( "mine" ) ),
      throwsA( isA<AuthException>().having( ( e ) => e.statusCode, "statusCode", 401 ) ),
    );
    expect( presented, [ "mine" ] );
  } );

  test( "a 401 with nothing stored rethrows without a retry", () async {
    final repo = repoWhere( ( _ ) => 401 );

    await expectLater(
      refreshRacingOtherWriter( repo, "mine", storeHolding( null ) ),
      throwsA( isA<AuthException>() ),
    );
    expect( presented, [ "mine" ] );
  } );

  test( "a non-401 failure rethrows without reading the store or retrying", () async {
    final repo = repoWhere( ( _ ) => 500 );

    await expectLater(
      refreshRacingOtherWriter( repo, "mine", storeHolding( "winner" ) ),
      throwsA( isA<AuthException>().having( ( e ) => e.statusCode, "statusCode", 500 ) ),
    );
    expect( presented, [ "mine" ] );
    expect( storeReads, 0 );
  } );

  test( "the retry is at most one: a 401 on the stored token too rethrows", () async {
    final repo = repoWhere( ( _ ) => 401 );

    await expectLater(
      refreshRacingOtherWriter( repo, "mine", storeHolding( "winner" ) ),
      throwsA( isA<AuthException>().having( ( e ) => e.statusCode, "statusCode", 401 ) ),
    );
    expect( presented, [ "mine", "winner" ] );
    expect( storeReads, 1 );
  } );
}
