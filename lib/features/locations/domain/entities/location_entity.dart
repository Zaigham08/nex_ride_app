import 'package:latlong2/latlong.dart';

class LocationEntity {
  final String title;
  final String address;
  final double latitude;
  final double longitude;
  final String? city;
  final String? country;
  final String? postalCode;
  final String? placeId;

  const LocationEntity({
    required this.title,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.city,
    this.country,
    this.postalCode,
    this.placeId,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  LocationEntity copyWith({
    String? title,
    String? address,
    double? latitude,
    double? longitude,
    String? city,
    String? country,
    String? postalCode,
    String? placeId,
  }) {
    return LocationEntity(
      title: title ?? this.title,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      city: city ?? this.city,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      placeId: placeId ?? this.placeId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationEntity &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;
}
