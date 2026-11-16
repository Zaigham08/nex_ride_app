import 'package:latlong2/latlong.dart';
import '../../../locations/domain/entities/route_entity.dart';

class FarePricingDetails {
  final String currency;
  final int recommendedFare;
  final int minimumAllowedFare;
  final int maximumAllowedFare;
  final int adjustmentStep;

  const FarePricingDetails({
    required this.currency,
    required this.recommendedFare,
    required this.minimumAllowedFare,
    required this.maximumAllowedFare,
    required this.adjustmentStep,
  });
}

class FareQuoteEntity {
  final String quoteId;
  final String riderUid;
  final String pickupAddress;
  final LatLng pickup;
  final String destinationAddress;
  final LatLng destination;
  final String vehicleCategory;
  final RouteEntity route;
  final FarePricingDetails pricing;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool consumed;

  const FareQuoteEntity({
    required this.quoteId,
    required this.riderUid,
    required this.pickupAddress,
    required this.pickup,
    required this.destinationAddress,
    required this.destination,
    required this.vehicleCategory,
    required this.route,
    required this.pricing,
    required this.createdAt,
    required this.expiresAt,
    this.consumed = false,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
