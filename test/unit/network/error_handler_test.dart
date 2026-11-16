import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/network/api_exception.dart';
import 'package:nex_ride_app/core/network/error_handler.dart';

void main() {
  group('ErrorHandler tests', () {
    test('returns ApiException as-is when already an ApiException', () {
      const original = ApiException(message: 'Forbidden', code: 'FORBIDDEN', statusCode: 403);
      final handled = ErrorHandler.handle(original);

      expect(handled.message, 'Forbidden');
      expect(handled.code, 'FORBIDDEN');
      expect(handled.statusCode, 403);
      expect(handled.isForbidden, isTrue);
    });

    test('parses Dio badResponse with backend error envelope', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/rides'),
        response: Response(
          requestOptions: RequestOptions(path: '/rides'),
          statusCode: 401,
          data: {
            'success': false,
            'message': 'Token expired',
            'error': {'code': 'UNAUTHORIZED', 'details': null},
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final handled = ErrorHandler.handle(dioError);

      expect(handled.statusCode, 401);
      expect(handled.code, 'UNAUTHORIZED');
      expect(handled.message, 'Token expired');
      expect(handled.isUnauthorized, isTrue);
    });

    test('maps connection timeout to friendly timeout error', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/rides'),
        type: DioExceptionType.connectionTimeout,
      );

      final handled = ErrorHandler.handle(dioError);

      expect(handled.code, 'TIMEOUT_ERROR');
      expect(handled.message, contains('timed out'));
    });

    test('maps connection error to network error', () {
      final dioError = DioException(
        requestOptions: RequestOptions(path: '/rides'),
        type: DioExceptionType.connectionError,
      );

      final handled = ErrorHandler.handle(dioError);

      expect(handled.code, 'NETWORK_ERROR');
      expect(handled.message, contains('internet connection'));
    });
  });
}
