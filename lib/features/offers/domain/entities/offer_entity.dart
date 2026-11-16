import '../../../drivers/domain/entities/driver_entity.dart';

class OfferEntity {
  final String offerId;
  final String rideId;
  final String driverUid;
  final String driverName;
  final double driverRating;
  final VehicleEntity vehicleDetails;
  final int offeredFare;
  final String currency;
  final String status; // PENDING, ACCEPTED, REJECTED, WITHDRAWN
  final DateTime createdAt;

  const OfferEntity({
    required this.offerId,
    required this.rideId,
    required this.driverUid,
    required this.driverName,
    required this.driverRating,
    required this.vehicleDetails,
    required this.offeredFare,
    required this.currency,
    required this.status,
    required this.createdAt,
  });

  bool get isPending => status == 'PENDING';
  bool get isAccepted => status == 'ACCEPTED';
  bool get isRejected => status == 'REJECTED';
  bool get isWithdrawn => status == 'WITHDRAWN';
}
