import 'package:dio/dio.dart';

import 'auth_repository.dart';
import 'auth_token_provider.dart';

/// Dio interceptor that adds the access token and refreshes it on a 401.
///
/// Reading the stored refresh token and persisting the rotated pair are callbacks, so the interceptor
/// does not import AuthBloc or SecureCredentialStore.
class AuthInterceptor extends Interceptor {
  final Dio             _dio;
  final AuthRepository  _repo;
  /// Reads the stored refresh token for the active server context.
  final Future<String?> Function() readRefreshToken;
  /// Persists the rotated token pair after a successful refresh.
  final Future<void>    Function( AuthTokens tokens ) onTokensRotated;
  /// Called when the session cannot be refreshed, so the app can sign the user out.
  final Future<void>    Function() onRefreshFailed;

  bool _refreshing = false;

  /// Creates an interceptor that sends requests through [dio] and refreshes through [repo].
  AuthInterceptor( {
    required Dio dio,
    required AuthRepository repo,
    required this.readRefreshToken,
    required this.onTokensRotated,
    required this.onRefreshFailed,
  } ) : _dio = dio, _repo = repo;

  @override
  void onRequest( RequestOptions options, RequestInterceptorHandler handler ) {
    if ( !options.headers.containsKey( "Authorization" ) ) {
      final token = readAccessToken();
      if ( token != null && _needsAuth( options.path ) ) {
        options.headers[ "Authorization" ] = "Bearer $token";
      }
    }
    handler.next( options );
  }

  @override
  Future<void> onError( DioException err, ErrorInterceptorHandler handler ) async {
    final response = err.response;
    final path     = err.requestOptions.path;
    final isAuth   = response?.statusCode == 401;
    final alreadyRetried =
        err.requestOptions.extra[ "_auth_retried" ] == true;
    final isAuthEndpoint = path.startsWith( "/auth/login" ) ||
                           path.startsWith( "/auth/refresh" );

    if ( !isAuth || alreadyRetried || isAuthEndpoint || _refreshing ) {
      handler.next( err );
      return;
    }

    _refreshing = true;
    try {
      final refresh = await readRefreshToken();
      if ( refresh == null ) {
        await onRefreshFailed();
        handler.next( err );
        return;
      }

      // The board polls every 60 s and wakes are rate-limited to one per 60 s, so this and the
      // background wake refresh on similar cadences rather than colliding rarely.
      final rotated = await refreshRacingOtherWriter( _repo, refresh, readRefreshToken );
      setAccessToken( rotated.accessToken );
      await onTokensRotated( rotated );

      final retryOpts        = err.requestOptions;
      retryOpts.extra[ "_auth_retried" ] = true;
      retryOpts.headers[ "Authorization" ] = "Bearer ${rotated.accessToken}";
      // A multipart body is single-use: the first attempt finalized it, and replaying the same FormData
      // throws inside fetch, so the retry would fail and read as a refresh failure. Clone it, with files
      // re-read from their source, so the refresh stays invisible to the user.
      // Design: src/docs/decisions/README.md (R-AUTH-retry-clone)
      if ( retryOpts.data is FormData ) {
        retryOpts.data = ( retryOpts.data as FormData ).clone();
      }

      final retry = await _dio.fetch<dynamic>( retryOpts );
      handler.resolve( retry );
    } catch ( _ ) {
      await onRefreshFailed();
      handler.next( err );
    } finally {
      _refreshing = false;
    }
  }

  bool _needsAuth( String path ) {
    // Public endpoints — skip injection.
    const skip = [ "/auth/login", "/auth/refresh", "/api/get-session-id" ];
    return !skip.any( ( p ) => path.startsWith( p ) );
  }
}
