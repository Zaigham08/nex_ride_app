import 'package:dio/dio.dart';
import 'api_exception.dart';

class ErrorHandler {
  static ApiException handle(dynamic error) {
    if (error is ApiException) {
      return error;
    }

    if (error is DioException) {
      return _handleDioException(error);
    }

    return ApiException(
      message: error?.toString() ?? 'An unexpected error occurred.',
      code: 'UNEXPECTED_ERROR',
    );
  }

  static ApiException _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Connection timed out. Please check your internet connection.',
          code: 'TIMEOUT_ERROR',
        );

      case DioExceptionType.badResponse:
        final response = error.response;
        final statusCode = response?.statusCode;

        if (response?.data is Map<String, dynamic>) {
          final data = response!.data as Map<String, dynamic>;
          final message = data['message'] as String? ?? 'Request failed';
          String errorCode = 'API_ERROR';
          dynamic details;

          if (data['error'] is Map<String, dynamic>) {
            final errorMap = data['error'] as Map<String, dynamic>;
            errorCode = errorMap['code'] as String? ?? errorCode;
            details = errorMap['details'];
          }

          // If detail list exists (FastAPI 422 standard)
          if (details == null && data['detail'] != null) {
            details = data['detail'];
          }

          return ApiException(
            message: message,
            code: errorCode,
            statusCode: statusCode,
            details: details,
          );
        }

        return ApiException(
          message: 'Server error occurred (${statusCode ?? "unknown"}).',
          code: 'SERVER_ERROR',
          statusCode: statusCode,
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Cannot connect to server. Please check your internet connection.',
          code: 'NETWORK_ERROR',
        );

      case DioExceptionType.cancel:
        return const ApiException(
          message: 'Request was cancelled.',
          code: 'REQUEST_CANCELLED',
        );

      default:
        return ApiException(
          message: error.message ?? 'An unexpected network error occurred.',
          code: 'NETWORK_ERROR',
        );
    }
  }
}
