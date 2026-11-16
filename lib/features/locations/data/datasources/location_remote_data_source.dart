import 'package:latlong2/latlong.dart';

import '../../../../core/network/dio_client.dart';
import '../models/location_model.dart';
import '../models/route_model.dart';

abstract class LocationRemoteDataSource {
  Future<List<LocationModel>> autocomplete({
    required String text,
    double? biasLat,
    double? biasLon,
    int limit = 5,
  });

  Future<LocationModel> reverseGeocode({
    required double lat,
    required double lon,
  });

  Future<List<LocationModel>> geocode({required String text, int limit = 5});

  Future<RouteModel> calculateRoute({
    required LatLng pickup,
    required LatLng destination,
    String mode = 'drive',
  });
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final DioClient _dioClient;

  LocationRemoteDataSourceImpl(this._dioClient);

  @override
  Future<List<LocationModel>> autocomplete({
    required String text,
    double? biasLat,
    double? biasLon,
    int limit = 5,
  }) async {
    final queryParams = <String, dynamic>{'text': text, 'limit': limit};
    if (biasLat != null) queryParams['bias_lat'] = biasLat;
    if (biasLon != null) queryParams['bias_lon'] = biasLon;

    final response = await _dioClient.get<List<LocationModel>>(
      '/locations/autocomplete',
      queryParameters: queryParams,
      fromJson: _parseLocationList,
    );
    return response.data ?? [];
  }

  @override
  Future<LocationModel> reverseGeocode({
    required double lat,
    required double lon,
  }) async {
    final response = await _dioClient.get<LocationModel>(
      '/locations/reverse',
      queryParameters: {'lat': lat, 'lon': lon},
      fromJson: (json) {
        if (json is List && json.isNotEmpty) {
          return LocationModel.fromJson(json.first as Map<String, dynamic>);
        }
        if (json is Map<String, dynamic>) {
          final features = json['features'];
          if (features is List && features.isNotEmpty) {
            return LocationModel.fromJson(
              features.first as Map<String, dynamic>,
            );
          }
          return LocationModel.fromJson(json);
        }
        throw const FormatException('Invalid reverse-geocoding response');
      },
    );
    if (response.data == null) {
      throw const FormatException('Reverse-geocoding response has no location');
    }
    return response.data!;
  }

  @override
  Future<List<LocationModel>> geocode({
    required String text,
    int limit = 5,
  }) async {
    final response = await _dioClient.get<List<LocationModel>>(
      '/locations/geocode',
      queryParameters: {'text': text, 'limit': limit},
      fromJson: _parseLocationList,
    );
    return response.data ?? [];
  }

  static List<LocationModel> _parseLocationList(dynamic json) {
    if (json is List) {
      return json
          .map((item) => LocationModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    if (json is Map<String, dynamic>) {
      final features = json['features'];
      if (features is List) {
        return features
            .map((item) => LocationModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [LocationModel.fromJson(json)];
    }
    throw const FormatException('Invalid location search response');
  }

  @override
  Future<RouteModel> calculateRoute({
    required LatLng pickup,
    required LatLng destination,
    String mode = 'drive',
  }) async {
    final response = await _dioClient.post<RouteModel>(
      '/locations/route',
      data: {
        'pickup': {'latitude': pickup.latitude, 'longitude': pickup.longitude},
        'destination': {
          'latitude': destination.latitude,
          'longitude': destination.longitude,
        },
        'mode': mode,
      },
      fromJson: (json) => RouteModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }
}
