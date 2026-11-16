import 'package:latlong2/latlong.dart';

class RouteEntity {
  final double distanceMeters;
  final double distanceKm;
  final double durationSeconds;
  final double durationMinutes;
  final List<LatLng> polylinePoints;

  const RouteEntity({
    required this.distanceMeters,
    required this.distanceKm,
    required this.durationSeconds,
    required this.durationMinutes,
    required this.polylinePoints,
  });

  bool get hasPoints => polylinePoints.isNotEmpty;
}
