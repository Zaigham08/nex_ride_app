import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:nex_ride_app/features/pricing/data/datasources/pricing_remote_data_source.dart';
import 'package:nex_ride_app/features/pricing/data/models/fare_quote_model.dart';
import 'package:nex_ride_app/features/pricing/data/repositories/pricing_repository_impl.dart';
import 'package:nex_ride_app/features/pricing/domain/entities/fare_quote_entity.dart';

class FakePricingRemoteDataSource implements PricingRemoteDataSource {
  @override
  Future<FareQuoteModel> getFareQuote({
    required LatLng pickup,
    required LatLng destination,
    String? pickupAddress,
    String? destinationAddress,
    String vehicleCategory = 'STANDARD',
  }) async {
    return FareQuoteModel(
      quoteId: 'quote_test_1',
      riderUid: 'rider_1',
      pickupAddress: pickupAddress ?? 'Pickup',
      pickupLatitude: pickup.latitude,
      pickupLongitude: pickup.longitude,
      destinationAddress: destinationAddress ?? 'Destination',
      destinationLatitude: destination.latitude,
      destinationLongitude: destination.longitude,
      vehicleCategory: vehicleCategory,
      pricing: const FarePricingDetails(
        currency: 'PKR',
        recommendedFare: 310,
        minimumAllowedFare: 280,
        maximumAllowedFare: 470,
        adjustmentStep: 10,
      ),
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
  }
}

void main() {
  group('PricingRepositoryImpl tests', () {
    test('fetches quote and returns FareQuoteEntity with exact boundaries', () async {
      final fakeRemote = FakePricingRemoteDataSource();
      final repository = PricingRepositoryImpl(fakeRemote);

      final quote = await repository.getFareQuote(
        pickup: const LatLng(31.52, 74.35),
        destination: const LatLng(31.47, 74.27),
        vehicleCategory: 'STANDARD',
      );

      expect(quote.quoteId, 'quote_test_1');
      expect(quote.pricing.recommendedFare, 310);
      expect(quote.pricing.minimumAllowedFare, 280);
      expect(quote.pricing.maximumAllowedFare, 470);
      expect(quote.pricing.adjustmentStep, 10);
      expect(quote.isExpired, isFalse);
    });
  });
}
