import '../../../drivers/data/models/driver_model.dart';
import '../../domain/entities/offer_entity.dart';

class OfferModel {
  final String offerId;
  final String rideId;
  final String driverUid;
  final String driverName;
  final double driverRating;
  final VehicleModel vehicleDetails;
  final int offeredFare;
  final String currency;
  final String status;
  final DateTime createdAt;

  const OfferModel({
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

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    VehicleModel vehicle;
    if (json['vehicle_details'] is Map<String, dynamic>) {
      vehicle =
          VehicleModel.fromJson(json['vehicle_details'] as Map<String, dynamic>);
    } else if (json['vehicle'] is Map<String, dynamic>) {
      vehicle = VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>);
    } else {
      vehicle = const VehicleModel(
        make: 'Standard',
        model: 'Car',
        color: 'White',
        registrationNumber: 'N/A',
        category: 'STANDARD',
      );
    }

    DateTime parseDate(dynamic val) {
      if (val is String) {
        return DateTime.tryParse(val) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return OfferModel(
      offerId: json['offer_id'] as String? ?? json['id'] as String? ?? '',
      rideId: json['ride_id'] as String? ?? '',
      driverUid: json['driver_uid'] as String? ?? '',
      driverName: json['driver_name'] as String? ?? 'Driver',
      driverRating: (json['driver_rating'] as num?)?.toDouble() ?? 5.0,
      vehicleDetails: vehicle,
      offeredFare: (json['offered_fare'] as num?)?.round() ?? 0,
      currency: json['currency'] as String? ?? 'PKR',
      status: json['status'] as String? ?? 'PENDING',
      createdAt: parseDate(json['created_at']),
    );
  }

  OfferEntity toEntity() {
    return OfferEntity(
      offerId: offerId,
      rideId: rideId,
      driverUid: driverUid,
      driverName: driverName,
      driverRating: driverRating,
      vehicleDetails: vehicleDetails.toEntity(),
      offeredFare: offeredFare,
      currency: currency,
      status: status,
      createdAt: createdAt,
    );
  }
}
