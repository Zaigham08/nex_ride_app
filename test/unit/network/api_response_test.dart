import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/network/api_response.dart';

void main() {
  group('ApiResponse parsing tests', () {
    test('parses success envelope with primitive data', () {
      final json = {
        'success': true,
        'message': 'Operation successful',
        'data': {'status': 'healthy'},
      };

      final response = ApiResponse.fromJson(json, (data) => data as Map<String, dynamic>);

      expect(response.success, isTrue);
      expect(response.message, 'Operation successful');
      expect(response.data?['status'], 'healthy');
    });

    test('parses envelope with null data gracefully', () {
      final json = {
        'success': true,
        'message': 'Logged out',
        'data': null,
      };

      final response = ApiResponse<dynamic>.fromJson(json, null);

      expect(response.success, isTrue);
      expect(response.message, 'Logged out');
      expect(response.data, isNull);
    });

    test('handles missing fields with safe defaults', () {
      final json = <String, dynamic>{};

      final response = ApiResponse<dynamic>.fromJson(json, null);

      expect(response.success, isFalse);
      expect(response.message, '');
      expect(response.data, isNull);
    });
  });
}
