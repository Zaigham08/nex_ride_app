import 'package:latlong2/latlong.dart';
import '../entities/fare_quote_entity.dart';

abstract class PricingRepository {
  Future<FareQuoteEntity> getFareQuote({
    required LatLng pickup,
    required LatLng destination,
    String? pickupAddress,
    String? destinationAddress,
    String vehicleCategory = 'STANDARD',
  });
}
