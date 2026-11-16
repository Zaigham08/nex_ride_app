import 'package:latlong2/latlong.dart';

class RideLocation {
  final String address;
  final double latitude;
  final double longitude;

  const RideLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  LatLng get latLng => LatLng(latitude, longitude);
}

class RideEntity {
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
  final String status; // SEARCHING, DRIVER_SELECTED, DRIVER_ARRIVING, DRIVER_ARRIVED, IN_PROGRESS, COMPLETED, CANCELLED, EXPIRED
  final String? cancellationReason;
  final String? cancelledBy;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? driverSelectedAt;
  final DateTime? driverArrivedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const RideEntity({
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

  bool get isSearching => status == 'SEARCHING';
  bool get isDriverSelected => status == 'DRIVER_SELECTED';
  bool get isDriverArriving => status == 'DRIVER_ARRIVING';
  bool get isDriverArrived => status == 'DRIVER_ARRIVED';
  bool get isInProgress => status == 'IN_PROGRESS';
  bool get isCompleted => status == 'COMPLETED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isExpired => status == 'EXPIRED';

  bool get isActive =>
      isSearching ||
      isDriverSelected ||
      isDriverArriving ||
      isDriverArrived ||
      isInProgress;
}
