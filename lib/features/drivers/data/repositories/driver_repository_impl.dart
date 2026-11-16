import '../../domain/entities/driver_entity.dart';
import '../../domain/repositories/driver_repository.dart';
import '../datasources/driver_remote_data_source.dart';

class DriverRepositoryImpl implements DriverRepository {
  final DriverRemoteDataSource _remoteDataSource;

  DriverRepositoryImpl(this._remoteDataSource);

  @override
  Future<DriverEntity> createProfile({
    required String make,
    required String model,
    required String color,
    required String registrationNumber,
    String category = 'STANDARD',
  }) async {
    final modelRes = await _remoteDataSource.createProfile(
      make: make,
      model: model,
      color: color,
      registrationNumber: registrationNumber,
      category: category,
    );
    return modelRes.toEntity();
  }

  @override
  Future<DriverEntity> getProfile() async {
    final modelRes = await _remoteDataSource.getProfile();
    return modelRes.toEntity();
  }

  @override
  Future<DriverEntity> updateProfile({
    String? make,
    String? model,
    String? color,
    String? registrationNumber,
    String? category,
  }) async {
    final modelRes = await _remoteDataSource.updateProfile(
      make: make,
      model: model,
      color: color,
      registrationNumber: registrationNumber,
      category: category,
    );
    return modelRes.toEntity();
  }

  @override
  Future<void> goOnline() => _remoteDataSource.goOnline();

  @override
  Future<void> goOffline() => _remoteDataSource.goOffline();

  @override
  Future<void> updateLocation({
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
  }) {
    return _remoteDataSource.updateLocation(
      latitude: latitude,
      longitude: longitude,
      heading: heading,
      speed: speed,
    );
  }

  @override
  Future<List<DriverEntity>> getNearbyDrivers({
    required double pickupLat,
    required double pickupLon,
    double radiusKm = 5.0,
    String? vehicleCategory,
  }) async {
    final models = await _remoteDataSource.getNearbyDrivers(
      pickupLat: pickupLat,
      pickupLon: pickupLon,
      radiusKm: radiusKm,
      vehicleCategory: vehicleCategory,
    );
    return models.map((m) => m.toEntity()).toList();
  }
}
