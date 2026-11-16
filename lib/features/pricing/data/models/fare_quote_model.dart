import 'package:latlong2/latlong.dart';
import '../../../locations/data/models/route_model.dart';
import '../../../locations/domain/entities/route_entity.dart';
import '../../domain/entities/fare_quote_entity.dart';

class FareQuoteModel {
  final String quoteId;
  final String riderUid;
  final String pickupAddress;
  final double pickupLatitude;
  final double pickupLongitude;
  final String destinationAddress;
  final double destinationLatitude;
  final double destinationLongitude;
  final String vehicleCategory;
  final RouteModel? route;
  final FarePricingDetails pricing;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool consumed;

  const FareQuoteModel({
    required this.quoteId,
    required this.riderUid,
    required this.pickupAddress,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.destinationAddress,
    required this.destinationLatitude,
    required this.destinationLongitude,
    required this.vehicleCategory,
    this.route,
    required this.pricing,
    required this.createdAt,
    required this.expiresAt,
    this.consumed = false,
  });

  factory FareQuoteModel.fromJson(Map<String, dynamic> json) {
    final pricingJson = json['pricing'] as Map<String, dynamic>? ?? {};

    DateTime parseDate(dynamic val) {
      if (val is String) {
        return DateTime.tryParse(val) ?? DateTime.now();
      }
      return DateTime.now();
    }

    RouteModel? routeModel;
    if (json['route'] is Map<String, dynamic>) {
      routeModel = RouteModel.fromJson(json['route'] as Map<String, dynamic>);
    }

    return FareQuoteModel(
      quoteId: json['quote_id'] as String? ?? '',
      riderUid: json['rider_uid'] as String? ?? '',
      pickupAddress: json['pickup_address'] as String? ?? '',
      pickupLatitude: (json['pickup_latitude'] as num?)?.toDouble() ??
          (json['pickup'] is Map
              ? (json['pickup']['latitude'] as num?)?.toDouble() ?? 0.0
              : 0.0),
      pickupLongitude: (json['pickup_longitude'] as num?)?.toDouble() ??
          (json['pickup'] is Map
              ? (json['pickup']['longitude'] as num?)?.toDouble() ?? 0.0
              : 0.0),
      destinationAddress: json['destination_address'] as String? ?? '',
      destinationLatitude: (json['destination_latitude'] as num?)?.toDouble() ??
          (json['destination'] is Map
              ? (json['destination']['latitude'] as num?)?.toDouble() ?? 0.0
              : 0.0),
      destinationLongitude: (json['destination_longitude'] as num?)?.toDouble() ??
          (json['destination'] is Map
              ? (json['destination']['longitude'] as num?)?.toDouble() ?? 0.0
              : 0.0),
      vehicleCategory: json['vehicle_category'] as String? ?? 'STANDARD',
      route: routeModel,
      pricing: FarePricingDetails(
        currency: pricingJson['currency'] as String? ?? 'PKR',
        recommendedFare: (pricingJson['recommended_fare'] as num?)?.round() ?? 0,
        minimumAllowedFare:
            (pricingJson['minimum_allowed_fare'] as num?)?.round() ?? 0,
        maximumAllowedFare:
            (pricingJson['maximum_allowed_fare'] as num?)?.round() ?? 0,
        adjustmentStep:
            (pricingJson['adjustment_step'] as num?)?.round() ?? 10,
      ),
      createdAt: parseDate(json['created_at']),
      expiresAt: parseDate(json['expires_at']),
      consumed: json['consumed'] as bool? ?? false,
    );
  }

  FareQuoteEntity toEntity() {
    return FareQuoteEntity(
      quoteId: quoteId,
      riderUid: riderUid,
      pickupAddress: pickupAddress,
      pickup: LatLng(pickupLatitude, pickupLongitude),
      destinationAddress: destinationAddress,
      destination: LatLng(destinationLatitude, destinationLongitude),
      vehicleCategory: vehicleCategory,
      route: route?.toEntity() ??
          RouteEntity(
            distanceMeters: 0,
            distanceKm: 0,
            durationSeconds: 0,
            durationMinutes: 0,
            polylinePoints: [
              LatLng(pickupLatitude, pickupLongitude),
              LatLng(destinationLatitude, destinationLongitude),
            ],
          ),
      pricing: pricing,
      createdAt: createdAt,
      expiresAt: expiresAt,
      consumed: consumed,
    );
  }
}
