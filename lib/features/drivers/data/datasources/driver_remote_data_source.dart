import '../../../../core/network/dio_client.dart';
import '../models/driver_model.dart';

abstract class DriverRemoteDataSource {
  Future<DriverModel> createProfile({
    required String make,
    required String model,
    required String color,
    required String registrationNumber,
    String category = 'STANDARD',
  });

  Future<DriverModel> getProfile();

  Future<DriverModel> updateProfile({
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

  Future<List<DriverModel>> getNearbyDrivers({
    required double pickupLat,
    required double pickupLon,
    double radiusKm = 5.0,
    String? vehicleCategory,
  });
}

class DriverRemoteDataSourceImpl implements DriverRemoteDataSource {
  final DioClient _dioClient;

  DriverRemoteDataSourceImpl(this._dioClient);

  @override
  Future<DriverModel> createProfile({
    required String make,
    required String model,
    required String color,
    required String registrationNumber,
    String category = 'STANDARD',
  }) async {
    final response = await _dioClient.post<DriverModel>(
      '/drivers/profile',
      data: {
        'make': make,
        'model': model,
        'color': color,
        'registration_number': registrationNumber,
        'category': category,
      },
      fromJson: (json) => DriverModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<DriverModel> getProfile() async {
    final response = await _dioClient.get<DriverModel>(
      '/drivers/me',
      fromJson: (json) => DriverModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<DriverModel> updateProfile({
    String? make,
    String? model,
    String? color,
    String? registrationNumber,
    String? category,
  }) async {
    final data = <String, dynamic>{};
    if (make != null) data['make'] = make;
    if (model != null) data['model'] = model;
    if (color != null) data['color'] = color;
    if (registrationNumber != null) {
      data['registration_number'] = registrationNumber;
    }
    if (category != null) data['category'] = category;

    final response = await _dioClient.patch<DriverModel>(
      '/drivers/me',
      data: data,
      fromJson: (json) => DriverModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<void> goOnline() async {
    await _dioClient.post<dynamic>('/drivers/online');
  }

  @override
  Future<void> goOffline() async {
    await _dioClient.post<dynamic>('/drivers/offline');
  }

  @override
  Future<void> updateLocation({
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
  }) async {
    await _dioClient.post<dynamic>(
      '/drivers/location',
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'heading': ?heading,
        'speed': ?speed,
      },
    );
  }

  @override
  Future<List<DriverModel>> getNearbyDrivers({
    required double pickupLat,
    required double pickupLon,
    double radiusKm = 5.0,
    String? vehicleCategory,
  }) async {
    final queryParams = <String, dynamic>{
      'pickup_lat': pickupLat,
      'pickup_lon': pickupLon,
      'radius_km': radiusKm,
    };
    if (vehicleCategory != null) {
      queryParams['vehicle_category'] = vehicleCategory;
    }

    final response = await _dioClient.get<List<DriverModel>>(
      '/drivers/nearby',
      queryParameters: queryParams,
      fromJson: (json) {
        if (json is List) {
          return json
              .map((e) => DriverModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return <DriverModel>[];
      },
    );
    return response.data ?? [];
  }
}
