import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/features/rides/data/models/ride_model.dart';

void main() {
  group('RideModel serialization & state tests', () {
    test('parses ride with SEARCHING state', () {
      final json = {
        'ride_id': 'ride_001',
        'quote_id': 'quote_001',
        'rider_uid': 'rider_1',
        'selected_driver_uid': null,
        'pickup': {'address': 'Airport', 'latitude': 31.52, 'longitude': 74.40},
        'destination': {'address': 'Mall', 'latitude': 31.47, 'longitude': 74.35},
        'vehicle_category': 'STANDARD',
        'distance_meters': 10500,
        'duration_seconds': 1500,
        'currency': 'PKR',
        'recommended_fare': 540,
        'minimum_allowed_fare': 490,
        'maximum_allowed_fare': 810,
        'rider_proposed_fare': 500,
        'final_agreed_fare': null,
        'status': AppConstants.statusSearching,
        'created_at': DateTime.now().toIso8601String(),
      };

      final model = RideModel.fromJson(json);
      final entity = model.toEntity();

      expect(entity.rideId, 'ride_001');
      expect(entity.isSearching, isTrue);
      expect(entity.isActive, isTrue);
      expect(entity.pickup.address, 'Airport');
      expect(entity.destination.address, 'Mall');
      expect(entity.riderProposedFare, 500);
      expect(entity.finalAgreedFare, isNull);
    });

    test('parses completed ride and flags inactive', () {
      final json = {
        'ride_id': 'ride_002',
        'quote_id': 'quote_002',
        'rider_uid': 'rider_1',
        'selected_driver_uid': 'driver_1',
        'pickup': {'address': 'Airport', 'latitude': 31.52, 'longitude': 74.40},
        'destination': {'address': 'Mall', 'latitude': 31.47, 'longitude': 74.35},
        'vehicle_category': 'STANDARD',
        'distance_meters': 10500,
        'duration_seconds': 1500,
        'currency': 'PKR',
        'recommended_fare': 540,
        'minimum_allowed_fare': 490,
        'maximum_allowed_fare': 810,
        'rider_proposed_fare': 500,
        'final_agreed_fare': 520,
        'status': AppConstants.statusCompleted,
        'created_at': DateTime.now().toIso8601String(),
      };

      final model = RideModel.fromJson(json);
      final entity = model.toEntity();

      expect(entity.isCompleted, isTrue);
      expect(entity.isActive, isFalse);
      expect(entity.finalAgreedFare, 520);
    });
  });
}
