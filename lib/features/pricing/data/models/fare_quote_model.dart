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
    // The backend wraps actual data under 'data' key
    final data = json['data'] as Map<String, dynamic>? ?? json;

    // Parse pricing (fare) details
    final fareJson = data['fare'] as Map<String, dynamic>? ?? {};

    // Build a temporary route map for RouteModel parsing
    final routeMap = <String, dynamic>{
      'distance': data['distance'],
      'duration': data['duration'],
      'geometry': data['route_geometry'],
    };

    RouteModel? routeModel;
    if (routeMap['geometry'] != null) {
      routeModel = RouteModel.fromJson(routeMap);
    }

    DateTime parseDate(dynamic val) {
      if (val is String) {
        return DateTime.tryParse(val) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return FareQuoteModel(
      quoteId: data['quote_id'] as String? ?? '',
      riderUid: data['rider_uid'] as String? ?? '',
      pickupAddress: data['pickup_address'] as String? ?? '',
      pickupLatitude: (data['pickup']?['latitude'] as num?)?.toDouble() ?? 0.0,
      pickupLongitude: (data['pickup']?['longitude'] as num?)?.toDouble() ?? 0.0,
      destinationAddress: data['destination_address'] as String? ?? '',
      destinationLatitude: (data['destination']?['latitude'] as num?)?.toDouble() ?? 0.0,
      destinationLongitude: (data['destination']?['longitude'] as num?)?.toDouble() ?? 0.0,
      vehicleCategory: data['vehicle_category'] as String? ?? 'STANDARD',
      route: routeModel,
      pricing: FarePricingDetails(
        currency: fareJson['currency'] as String? ?? 'PKR',
        recommendedFare: (fareJson['recommended'] as num?)?.round() ??
            (fareJson['recommended_fare'] as num?)?.round() ?? 0,
        minimumAllowedFare: (fareJson['minimum_allowed'] as num?)?.round() ??
            (fareJson['minimum_allowed_fare'] as num?)?.round() ?? 0,
        maximumAllowedFare: (fareJson['maximum_allowed'] as num?)?.round() ??
            (fareJson['maximum_allowed_fare'] as num?)?.round() ?? 0,
        adjustmentStep: (fareJson['adjustment_step'] as num?)?.round() ?? 10,
      ),
      createdAt: parseDate(data['created_at']),
      expiresAt: parseDate(data['expires_at']),
      consumed: data['consumed'] as bool? ?? false,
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
