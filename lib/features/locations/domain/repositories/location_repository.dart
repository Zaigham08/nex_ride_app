import 'package:latlong2/latlong.dart';
import '../entities/location_entity.dart';
import '../entities/route_entity.dart';

abstract class LocationRepository {
  Future<List<LocationEntity>> autocomplete({
    required String text,
    double? biasLat,
    double? biasLon,
    int limit = 5,
  });

  Future<LocationEntity> reverseGeocode({
    required double lat,
    required double lon,
  });

  Future<List<LocationEntity>> geocode({
    required String text,
    int limit = 5,
  });

  Future<RouteEntity> calculateRoute({
    required LatLng pickup,
    required LatLng destination,
    String mode = 'drive',
  });
}
