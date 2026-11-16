import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/features/pricing/data/models/fare_quote_model.dart';

void main() {
  group('FareQuoteModel serialization tests', () {
    test('parses full backend fare quote payload and pricing boundaries', () {
      final json = {
        'quote_id': 'quote_abc_123',
        'rider_uid': 'rider_xyz',
        'pickup_address': 'Lahore Airport',
        'pickup_latitude': 31.5216,
        'pickup_longitude': 74.4036,
        'destination_address': 'Packages Mall',
        'destination_latitude': 31.4789,
        'destination_longitude': 74.3541,
        'vehicle_category': 'STANDARD',
        'route': {
          'distance_meters': 10500,
          'distance_km': 10.5,
          'duration_seconds': 1500,
          'duration_minutes': 25.0,
          'geometry': {
            'coordinates': [
              [74.4036, 31.5216],
              [74.3541, 31.4789]
            ]
          }
        },
        'pricing': {
          'currency': 'PKR',
          'recommended_fare': 540,
          'minimum_allowed_fare': 490,
          'maximum_allowed_fare': 810,
          'adjustment_step': 10
        },
        'created_at': DateTime.now().toIso8601String(),
        'expires_at': DateTime.now().add(const Duration(minutes: 5)).toIso8601String(),
        'consumed': false
      };

      final model = FareQuoteModel.fromJson(json);

      expect(model.quoteId, 'quote_abc_123');
      expect(model.vehicleCategory, 'STANDARD');
      expect(model.pricing.recommendedFare, 540);
      expect(model.pricing.minimumAllowedFare, 490);
      expect(model.pricing.maximumAllowedFare, 810);
      expect(model.pricing.adjustmentStep, 10);

      final entity = model.toEntity();
      expect(entity.isExpired, isFalse);
      expect(entity.route.polylinePoints.length, 2);
      expect(entity.route.polylinePoints.first.latitude, 31.5216);
      expect(entity.route.polylinePoints.first.longitude, 74.4036);
    });
  });
}
