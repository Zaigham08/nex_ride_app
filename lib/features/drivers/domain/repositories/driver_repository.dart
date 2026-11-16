import '../entities/driver_entity.dart';

abstract class DriverRepository {
  Future<DriverEntity> createProfile({
    required String make,
    required String model,
    required String color,
    required String registrationNumber,
    String category = 'STANDARD',
  });

  Future<DriverEntity> getProfile();

  Future<DriverEntity> updateProfile({
    String? make,
    String? model,
    String? color,
    String? registrationNumber,
    String? category,
  });

  Future<void> goOnline();
  Future<void> goOffline();

  Future<void> updateLocation({
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
  });

  Future<List<DriverEntity>> getNearbyDrivers({
    required double pickupLat,
    required double pickupLon,
    double radiusKm = 5.0,
    String? vehicleCategory,
  });
}
