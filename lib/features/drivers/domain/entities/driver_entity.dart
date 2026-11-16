class VehicleEntity {
  final String make;
  final String model;
  final String color;
  final String registrationNumber;
  final String category; // BIKE, RICKSHAW, STANDARD, COMFORT, AC

  const VehicleEntity({
    required this.make,
    required this.model,
    required this.color,
    required this.registrationNumber,
    required this.category,
  });

  String get displayName => '$color $make $model ($registrationNumber)';
}

class DriverEntity {
  final String uid;
  final VehicleEntity vehicle;
  final String verificationStatus; // VERIFIED, PENDING, REJECTED
  final String availabilityStatus; // OFFLINE, AVAILABLE, BUSY
  final double rating;
  final int totalRides;
  final double? latitude;
  final double? longitude;
  final double? heading;
  final double? speed;

  const DriverEntity({
    required this.uid,
    required this.vehicle,
    required this.verificationStatus,
    required this.availabilityStatus,
    required this.rating,
    required this.totalRides,
    this.latitude,
    this.longitude,
    this.heading,
    this.speed,
  });

  bool get isOnline => availabilityStatus == 'AVAILABLE';
  bool get isBusy => availabilityStatus == 'BUSY';
  bool get isVerified => verificationStatus == 'VERIFIED';
}
