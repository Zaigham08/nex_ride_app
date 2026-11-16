import '../../domain/entities/ride_entity.dart';

class RideModel {
  final String rideId;
  final String quoteId;
  final String riderUid;
  final String? selectedDriverUid;
  final RideLocation pickup;
  final RideLocation destination;
  final String vehicleCategory;
  final double distanceMeters;
  final double durationSeconds;
  final String currency;
  final int recommendedFare;
  final int minimumAllowedFare;
  final int maximumAllowedFare;
  final int riderProposedFare;
  final int? finalAgreedFare;
  final String status;
  final String? cancellationReason;
  final String? cancelledBy;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? driverSelectedAt;
  final DateTime? driverArrivedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const RideModel({
    required this.rideId,
    required this.quoteId,
    required this.riderUid,
    this.selectedDriverUid,
    required this.pickup,
    required this.destination,
    required this.vehicleCategory,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.currency,
    required this.recommendedFare,
    required this.minimumAllowedFare,
    required this.maximumAllowedFare,
    required this.riderProposedFare,
    this.finalAgreedFare,
    required this.status,
    this.cancellationReason,
    this.cancelledBy,
    required this.createdAt,
    this.updatedAt,
    this.driverSelectedAt,
    this.driverArrivedAt,
    this.startedAt,
    this.completedAt,
  });

  factory RideModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic val) {
      if (val is String) {
        return DateTime.tryParse(val);
      }
      return null;
    }

    RideLocation parseLocation(dynamic val, String prefix) {
      if (val is Map<String, dynamic>) {
        return RideLocation(
          address: val['address'] as String? ?? '',
          latitude: (val['latitude'] as num?)?.toDouble() ?? 0.0,
          longitude: (val['longitude'] as num?)?.toDouble() ?? 0.0,
        );
      }
      return RideLocation(
        address: json['${prefix}_address'] as String? ?? '',
        latitude: (json['${prefix}_latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (json['${prefix}_longitude'] as num?)?.toDouble() ?? 0.0,
      );
    }

    return RideModel(
      rideId: json['ride_id'] as String? ?? json['id'] as String? ?? '',
      quoteId: json['quote_id'] as String? ?? '',
      riderUid: json['rider_uid'] as String? ?? '',
      selectedDriverUid: json['selected_driver_uid'] as String?,
      pickup: parseLocation(json['pickup'], 'pickup'),
      destination: parseLocation(json['destination'], 'destination'),
      vehicleCategory: json['vehicle_category'] as String? ?? 'STANDARD',
      distanceMeters: (json['distance_meters'] as num?)?.toDouble() ?? 0.0,
      durationSeconds: (json['duration_seconds'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'PKR',
      recommendedFare: (json['recommended_fare'] as num?)?.round() ?? 0,
      minimumAllowedFare: (json['minimum_allowed_fare'] as num?)?.round() ?? 0,
      maximumAllowedFare: (json['maximum_allowed_fare'] as num?)?.round() ?? 0,
      riderProposedFare: (json['rider_proposed_fare'] as num?)?.round() ?? 0,
      finalAgreedFare: (json['final_agreed_fare'] as num?)?.round(),
      status: json['status'] as String? ?? 'SEARCHING',
      cancellationReason: json['cancellation_reason'] as String?,
      cancelledBy: json['cancelled_by'] as String?,
      createdAt: parseDate(json['created_at']) ?? DateTime.now(),
      updatedAt: parseDate(json['updated_at']),
      driverSelectedAt: parseDate(json['driver_selected_at']),
      driverArrivedAt: parseDate(json['driver_arrived_at']),
      startedAt: parseDate(json['started_at']),
      completedAt: parseDate(json['completed_at']),
    );
  }

  RideEntity toEntity() {
    return RideEntity(
      rideId: rideId,
      quoteId: quoteId,
      riderUid: riderUid,
      selectedDriverUid: selectedDriverUid,
      pickup: pickup,
      destination: destination,
      vehicleCategory: vehicleCategory,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
      currency: currency,
      recommendedFare: recommendedFare,
      minimumAllowedFare: minimumAllowedFare,
      maximumAllowedFare: maximumAllowedFare,
      riderProposedFare: riderProposedFare,
      finalAgreedFare: finalAgreedFare,
      status: status,
      cancellationReason: cancellationReason,
      cancelledBy: cancelledBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
      driverSelectedAt: driverSelectedAt,
      driverArrivedAt: driverArrivedAt,
      startedAt: startedAt,
      completedAt: completedAt,
    );
  }
}
