import 'package:latlong2/latlong.dart';
import '../../../../core/network/dio_client.dart';
import '../models/fare_quote_model.dart';

abstract class PricingRemoteDataSource {
  Future<FareQuoteModel> getFareQuote({
    required LatLng pickup,
    required LatLng destination,
    String? pickupAddress,
    String? destinationAddress,
    String vehicleCategory = 'STANDARD',
  });
}

class PricingRemoteDataSourceImpl implements PricingRemoteDataSource {
  final DioClient _dioClient;

  PricingRemoteDataSourceImpl(this._dioClient);

  @override
  Future<FareQuoteModel> getFareQuote({
    required LatLng pickup,
    required LatLng destination,
    String? pickupAddress,
    String? destinationAddress,
    String vehicleCategory = 'STANDARD',
  }) async {
    final response = await _dioClient.post<FareQuoteModel>(
      '/pricing/quote',
      data: {
        'pickup': {
          'latitude': pickup.latitude,
          'longitude': pickup.longitude,
        },
        'pickup_address': ?pickupAddress,
        'destination': {
          'latitude': destination.latitude,
          'longitude': destination.longitude,
        },
        'destination_address': ?destinationAddress,
        'vehicle_category': vehicleCategory,
      },
      fromJson: (json) => FareQuoteModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }
}
