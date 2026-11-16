import '../../domain/entities/driver_entity.dart';

class VehicleModel {
  final String make;
  final String model;
  final String color;
  final String registrationNumber;
  final String category;

  const VehicleModel({
    required this.make,
    required this.model,
    required this.color,
    required this.registrationNumber,
    required this.category,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      make: json['make'] as String? ?? '',
      model: json['model'] as String? ?? '',
      color: json['color'] as String? ?? '',
      registrationNumber: json['registration_number'] as String? ?? '',
      category: json['category'] as String? ?? 'STANDARD',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'make': make,
      'model': model,
      'color': color,
      'registration_number': registrationNumber,
      'category': category,
    };
  }

  VehicleEntity toEntity() {
    return VehicleEntity(
      make: make,
      model: model,
      color: color,
      registrationNumber: registrationNumber,
      category: category,
    );
  }
}

class DriverModel {
  final String uid;
  final VehicleModel vehicle;
  final String verificationStatus;
  final String availabilityStatus;
  final double rating;
  final int totalRides;
  final double? latitude;
  final double? longitude;
  final double? heading;
  final double? speed;

  const DriverModel({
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

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    VehicleModel vehicle;
    if (json['vehicle'] is Map<String, dynamic>) {
      vehicle = VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>);
    } else {
      vehicle = VehicleModel(
        make: json['make'] as String? ?? '',
        model: json['model'] as String? ?? '',
        color: json['color'] as String? ?? '',
        registrationNumber: json['registration_number'] as String? ?? '',
        category: json['category'] as String? ?? 'STANDARD',
      );
    }

    return DriverModel(
      uid: json['uid'] as String? ?? json['driver_uid'] as String? ?? '',
      vehicle: vehicle,
      verificationStatus: json['verification_status'] as String? ?? 'VERIFIED',
      availabilityStatus: json['availability_status'] as String? ?? 'AVAILABLE',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      totalRides: (json['total_rides'] as num?)?.toInt() ?? 0,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      heading: (json['heading'] as num?)?.toDouble(),
      speed: (json['speed'] as num?)?.toDouble(),
    );
  }

  DriverEntity toEntity() {
    return DriverEntity(
      uid: uid,
      vehicle: vehicle.toEntity(),
      verificationStatus: verificationStatus,
      availabilityStatus: availabilityStatus,
      rating: rating,
      totalRides: totalRides,
      latitude: latitude,
      longitude: longitude,
      heading: heading,
      speed: speed,
    );
  }
}
