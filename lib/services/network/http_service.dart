import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/logging/log_redaction.dart';
import '../../core/logging/logger.dart';

/// Returns log metadata naming the request [path] without its query string.
///
/// The query string is left out because it can carry a credential.
LogContext requestLogContext( String path ) => LogContext( metadata: { 'path': path.split( '?' ).first } );

/// HTTP service for making requests to the Lupin FastAPI backend.
/// 
/// Provides a centralized interface for all HTTP communications with
/// the backend server, including TTS requests, session management,
/// and file uploads.
class HttpService {
  final Dio _dio;
  
  /// Creates a new HTTP service instance.
  /// 
  /// Requires:
  ///   - dio must be a non-null, properly configured Dio instance
  /// 
  /// Ensures:
  ///   - Service is configured with appropriate timeouts and headers
  ///   - Logging interceptors are installed for debugging
  ///   - Base URL is set to the configured API endpoint
  HttpService(this._dio) {
    _configureDio();
  }
  
  /// Marker in the Dio's `options.extra` that makes a shared Dio configure only once.
  ///
  /// More than one `HttpService` can wrap the DI singleton. Without the marker each
  /// constructor re-adds the logging interceptors. That doubles the log output per request and
  /// makes a reader think the request was sent twice.
  static const String _configuredMarker = '_lupin_http_configured';

  void _configureDio() {
    // Idempotent: if another HttpService instance already configured this
    // Dio, skip — re-adding interceptors would double the logging output.
    if (_dio.options.extra[_configuredMarker] == true) return;
    _dio.options.extra[_configuredMarker] = true;

    // Configure base URL
    _dio.options.baseUrl = AppConstants.apiBaseUrl;

    // Configure timeouts
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.sendTimeout = const Duration(seconds: 30);

    // Configure headers
    _dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Verbose body logging is a DEBUG-ONLY diagnostic, and even there it is
    // scrubbed (row a7de7d69). Three controls, deliberately independent:
    //   1. `kDebugMode` — a release APK registers this interceptor at all.
    //   2. `requestHeader: false` — the Authorization header is never offered
    //      to the sink. Method and URI still reach it via the wrapper below,
    //      which is what device checks actually read.
    //   3. `redactSecrets` — anything that still prints is masked, so a token
    //      carried in a field we did not anticipate does not reach logcat.
    // A credential therefore needs two of the three to fail, not one.
    if ( kDebugMode ) {
      _dio.interceptors.add(LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print('[HTTP] ${redactSecrets(obj.toString())}'),
      ));
    }

    // Method and path only: the query string can carry a token, and this wrapper runs in release builds too.
    // The lines are debug entries, so a release console (warning and above) does not show them.
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        Logger.debug( 'Request: ${options.method} ${_uriWithoutQuery( options.uri )}', tag: 'HTTP' );
        handler.next(options);
      },
      onResponse: (response, handler) {
        Logger.debug( 'Response: ${response.statusCode} ${_uriWithoutQuery( response.requestOptions.uri )}', tag: 'HTTP' );
        handler.next(response);
      },
      onError: (error, handler) {
        Logger.debug( 'Error: ${error.type.name} ${_uriWithoutQuery( error.requestOptions.uri )}', tag: 'HTTP' );
        handler.next(error);
      },
    ));
  }

  /// Returns [uri] as scheme, host, port and path.
  ///
  /// The userinfo, query string and fragment are dropped.
  static String _uriWithoutQuery( Uri uri ) => '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}${uri.path}';

  /// Retrieves a new session ID from the FastAPI backend.
  /// 
  /// Requires:
  ///   - Backend server must be running and accessible
  ///   - Network connectivity must be available
  /// 
  /// Ensures:
  ///   - Returns a Map containing the session ID and related metadata
  ///   - Session ID can be used for WebSocket authentication
  /// 
  /// Raises:
  ///   - DioException if network request fails
  ///   - FormatException if response format is invalid
  Future<Map<String, dynamic>> getSessionId() async {
    try {
      final response = await _dio.get('/api/get-session-id');
      return response.data;
    } catch (e, st) {
      Logger.error( 'Session ID request failed', tag: 'HTTP', error: e, stackTrace: st, context: requestLogContext( '/api/get-session-id' ) );
      rethrow;
    }
  }
  
  /// Performs a generic GET request to the specified path.
  /// 
  /// Requires:
  ///   - path must be a valid API endpoint path
  ///   - queryParameters (if provided) must contain valid key-value pairs
  /// 
  /// Ensures:
  ///   - Returns HTTP response with the requested data
  ///   - Response type T matches the expected response format
  ///   - Request is logged for debugging purposes
  /// 
  /// Raises:
  ///   - DioException if HTTP request fails
  ///   - FormatException if response cannot be parsed as type T
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e, st) {
      Logger.error( 'GET request failed', tag: 'HTTP', error: e, stackTrace: st, context: requestLogContext( path ) );
      rethrow;
    }
  }
  
  /// Performs a generic POST request to the specified path.
  /// 
  /// Requires:
  ///   - path must be a valid API endpoint path
  ///   - data (if provided) must be serializable to JSON or form data
  /// 
  /// Ensures:
  ///   - Returns HTTP response with the server's response data
  ///   - Request body is properly encoded and sent
  ///   - Response type T matches the expected response format
  /// 
  /// Raises:
  ///   - DioException if HTTP request fails
  ///   - FormatException if data cannot be serialized or response parsed
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e, st) {
      Logger.error( 'POST request failed', tag: 'HTTP', error: e, stackTrace: st, context: requestLogContext( path ) );
      rethrow;
    }
  }
  
  /// Performs a generic PUT request to the specified path.
  /// 
  /// Requires:
  ///   - path must be a valid API endpoint path
  ///   - data (if provided) must be serializable to JSON
  /// 
  /// Ensures:
  ///   - Returns HTTP response indicating update success or failure
  ///   - Resource at the specified path is updated with provided data
  ///   - Response type T matches the expected response format
  /// 
  /// Raises:
  ///   - DioException if HTTP request fails
  ///   - FormatException if data cannot be serialized
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e, st) {
      Logger.error( 'PUT request failed', tag: 'HTTP', error: e, stackTrace: st, context: requestLogContext( path ) );
      rethrow;
    }
  }
  
  /// Performs a generic DELETE request to the specified path.
  /// 
  /// Requires:
  ///   - path must be a valid API endpoint path
  ///   - User must have permission to delete the specified resource
  /// 
  /// Ensures:
  ///   - Returns HTTP response indicating deletion success or failure
  ///   - Resource at the specified path is removed (if successful)
  ///   - Response type T matches the expected response format
  /// 
  /// Raises:
  ///   - DioException if HTTP request fails
  ///   - UnauthorizedException if user lacks deletion permissions
  Future<Response<T>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e, st) {
      Logger.error( 'DELETE request failed', tag: 'HTTP', error: e, stackTrace: st, context: requestLogContext( path ) );
      rethrow;
    }
  }
}