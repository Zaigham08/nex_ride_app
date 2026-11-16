import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../firebase/firebase_auth_service.dart';

class AuthInterceptor extends QueuedInterceptor {
  final FirebaseAuthService _authService;
  final Dio _dio;

  AuthInterceptor(this._authService, this._dio);

  static const String _retryKey = 'auth_retry_count';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Only attach bearer token if user is signed in
    if (_authService.isAuthenticated) {
      final token = await _authService.getIdToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;

    // Check if 401 Unauthorized and not already retried
    if (response?.statusCode == 401 && _authService.isAuthenticated) {
      final retryCount = (err.requestOptions.extra[_retryKey] as int?) ?? 0;

      if (retryCount < 1) {
        try {
          debugPrint('AuthInterceptor: 401 encountered. Refreshing Firebase ID token...');
          final refreshedToken = await _authService.getIdToken(forceRefresh: true);

          if (refreshedToken != null && refreshedToken.isNotEmpty) {
            final requestOptions = err.requestOptions;
            requestOptions.headers['Authorization'] = 'Bearer $refreshedToken';
            requestOptions.extra[_retryKey] = retryCount + 1;

            final retryResponse = await _dio.fetch(requestOptions);
            return handler.resolve(retryResponse);
          }
        } catch (e) {
          debugPrint('AuthInterceptor: Token refresh failed: $e');
        }
      }
    }

    handler.next(err);
  }
}
