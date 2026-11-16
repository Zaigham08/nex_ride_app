import 'package:latlong2/latlong.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_remote_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationRemoteDataSource _remoteDataSource;

  LocationRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<LocationEntity>> autocomplete({
    required String text,
    double? biasLat,
    double? biasLon,
    int limit = 5,
  }) async {
    final models = await _remoteDataSource.autocomplete(
      text: text,
      biasLat: biasLat,
      biasLon: biasLon,
      limit: limit,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<LocationEntity> reverseGeocode({
    required double lat,
    required double lon,
  }) async {
    final model = await _remoteDataSource.reverseGeocode(lat: lat, lon: lon);
    return model.toEntity();
  }

  @override
  Future<List<LocationEntity>> geocode({
    required String text,
    int limit = 5,
  }) async {
    final models = await _remoteDataSource.geocode(text: text, limit: limit);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<RouteEntity> calculateRoute({
    required LatLng pickup,
    required LatLng destination,
    String mode = 'drive',
  }) async {
    final model = await _remoteDataSource.calculateRoute(
      pickup: pickup,
      destination: destination,
      mode: mode,
    );
    return model.toEntity();
  }
}
