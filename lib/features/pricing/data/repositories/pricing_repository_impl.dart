import 'package:latlong2/latlong.dart';
import '../../domain/entities/fare_quote_entity.dart';
import '../../domain/repositories/pricing_repository.dart';
import '../datasources/pricing_remote_data_source.dart';

class PricingRepositoryImpl implements PricingRepository {
  final PricingRemoteDataSource _remoteDataSource;

  PricingRepositoryImpl(this._remoteDataSource);

  @override
  Future<FareQuoteEntity> getFareQuote({
    required LatLng pickup,
    required LatLng destination,
    String? pickupAddress,
    String? destinationAddress,
    String vehicleCategory = 'STANDARD',
  }) async {
    final model = await _remoteDataSource.getFareQuote(
      pickup: pickup,
      destination: destination,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      vehicleCategory: vehicleCategory,
    );
    return model.toEntity();
  }
}
