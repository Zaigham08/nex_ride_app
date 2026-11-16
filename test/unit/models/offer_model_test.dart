import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/features/offers/data/models/offer_model.dart';

void main() {
  group('OfferModel serialization tests', () {
    test('parses driver counteroffer JSON', () {
      final json = {
        'offer_id': 'offer_101',
        'ride_id': 'ride_001',
        'driver_uid': 'driver_99',
        'driver_name': 'Tariq Driver',
        'driver_rating': 4.9,
        'vehicle_details': {
          'make': 'Toyota',
          'model': 'Corolla',
          'color': 'White',
          'registration_number': 'LEA-1234',
          'category': 'STANDARD',
        },
        'offered_fare': 520,
        'currency': 'PKR',
        'status': AppConstants.offerStatusPending,
        'created_at': DateTime.now().toIso8601String(),
      };

      final model = OfferModel.fromJson(json);
      final entity = model.toEntity();

      expect(entity.offerId, 'offer_101');
      expect(entity.driverName, 'Tariq Driver');
      expect(entity.driverRating, 4.9);
      expect(entity.offeredFare, 520);
      expect(entity.isPending, isTrue);
      expect(entity.vehicleDetails.displayName, 'White Toyota Corolla (LEA-1234)');
    });
  });
}
