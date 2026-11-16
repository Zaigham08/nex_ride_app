import '../../domain/entities/location_entity.dart';

class LocationModel {
  final String title;
  final String address;
  final double latitude;
  final double longitude;
  final String? city;
  final String? country;
  final String? postalCode;
  final String? placeId;

  const LocationModel({
    required this.title,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.city,
    this.country,
    this.postalCode,
    this.placeId,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    // Check if GeoJSON Feature format
    if (json.containsKey('properties')) {
      final props = json['properties'] as Map<String, dynamic>? ?? {};
      final formatted =
          props['formatted_address'] as String? ??
          props['formatted'] as String? ??
          props['address_line1'] as String? ??
          '';
      final name =
          props['name'] as String? ??
          props['address_line1'] as String? ??
          formatted;

      double lat = (props['lat'] as num?)?.toDouble() ?? 0.0;
      double lon = (props['lon'] as num?)?.toDouble() ?? 0.0;

      // Check geometry if lat/lon not in properties
      if (lat == 0.0 && json.containsKey('geometry')) {
        final geom = json['geometry'] as Map<String, dynamic>? ?? {};
        final coords = geom['coordinates'] as List<dynamic>? ?? [];
        if (coords.length >= 2) {
          lon = (coords[0] as num).toDouble();
          lat = (coords[1] as num).toDouble();
        }
      }

      return LocationModel(
        title: name.isNotEmpty ? name : formatted,
        address: formatted.isNotEmpty ? formatted : name,
        latitude: lat,
        longitude: lon,
        city: props['city'] as String?,
        country: props['country'] as String?,
        postalCode: props['postal_code'] as String?,
        placeId: json['place_id'] as String? ?? json['id'] as String?,
      );
    }

    // Flat structure
    final formatted =
        json['formatted_address'] as String? ??
        json['formatted'] as String? ??
        json['address'] as String? ??
        json['name'] as String? ??
        '';
    final name =
        json['name'] as String? ?? json['title'] as String? ?? formatted;

    final lat = (json['lat'] ?? json['latitude'] as num?)?.toDouble() ?? 0.0;
    final lon = (json['lon'] ?? json['longitude'] as num?)?.toDouble() ?? 0.0;

    return LocationModel(
      title: name.isNotEmpty
          ? name
          : (formatted.isNotEmpty ? formatted : 'Selected Location'),
      address: formatted.isNotEmpty ? formatted : name,
      latitude: lat,
      longitude: lon,
      city: json['city'] as String?,
      country: json['country'] as String?,
      postalCode: json['postal_code'] as String?,
      placeId: json['place_id'] as String?,
    );
  }

  LocationEntity toEntity() {
    return LocationEntity(
      title: title,
      address: address,
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
      postalCode: postalCode,
      placeId: placeId,
    );
  }
}
