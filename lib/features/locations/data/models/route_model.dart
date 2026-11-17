import 'package:latlong2/latlong.dart';
import '../../domain/entities/route_entity.dart';

class RouteModel {
  final double distanceMeters;
  final double distanceKm;
  final double durationSeconds;
  final double durationMinutes;
  final List<LatLng> polylinePoints;

  const RouteModel({
    required this.distanceMeters,
    required this.distanceKm,
    required this.durationSeconds,
    required this.durationMinutes,
    required this.polylinePoints,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    final distanceMeters = (json['distance']?['meters'] as num?)?.toDouble() ??
        ((json['distance']?['kilometers'] as num?)?.toDouble() ?? 0.0) * 1000;
    final distanceKm = (json['distance']?['kilometers'] as num?)?.toDouble() ??
        (distanceMeters / 1000);

    final durationSeconds = (json['duration']?['seconds'] as num?)?.toDouble() ??
        ((json['duration']?['minutes'] as num?)?.toDouble() ?? 0.0) * 60;
    final durationMinutes = (json['duration']?['minutes'] as num?)?.toDouble() ??
        (durationSeconds / 60);

    final points = <LatLng>[];

    // Check geometry
    if (json.containsKey('geometry')) {
      final geom = json['geometry'];
      if (geom is Map<String, dynamic>) {
        final coords = geom['coordinates'];
        if (coords is List) {
          _extractPoints(coords, points);
        }
      } else if (geom is List) {
        _extractPoints(geom, points);
      }
    }

    return RouteModel(
      distanceMeters: distanceMeters,
      distanceKm: distanceKm,
      durationSeconds: durationSeconds,
      durationMinutes: durationMinutes,
      polylinePoints: points,
    );
  }

  static void _extractPoints(List<dynamic> list, List<LatLng> target) {
    if (list.isEmpty) return;

    // Check if element is [lon, lat]
    if (list.first is num) {
      if (list.length >= 2) {
        final lon = (list[0] as num).toDouble();
        final lat = (list[1] as num).toDouble();
        target.add(LatLng(lat, lon));
      }
      return;
    }

    if (list.first is List) {
      for (final item in list) {
        if (item is List) {
          if (item.isNotEmpty && item.first is num) {
            final lon = (item[0] as num).toDouble();
            final lat = (item[1] as num).toDouble();
            target.add(LatLng(lat, lon));
          } else if (item.isNotEmpty && item.first is List) {
            _extractPoints(item, target);
          }
        }
      }
    }
  }

  RouteEntity toEntity() {
    return RouteEntity(
      distanceMeters: distanceMeters,
      distanceKm: distanceKm,
      durationSeconds: durationSeconds,
      durationMinutes: durationMinutes,
      polylinePoints: polylinePoints,
    );
  }
}
