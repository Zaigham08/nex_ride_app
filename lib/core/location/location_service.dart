import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'location_permission.dart';

abstract class LocationService {
  Future<Position?> getCurrentPosition();
  Stream<Position> getPositionStream({
    int intervalDurationSeconds = 5,
    int distanceFilterMeters = 10,
  });
  Future<LocationPermissionState> checkPermissions();
}

class LocationServiceImpl implements LocationService {
  @override
  Future<LocationPermissionState> checkPermissions() {
    return LocationPermissionHandler.checkAndRequestPermission();
  }

  @override
  Future<Position?> getCurrentPosition() async {
    try {
      // final perm = await checkPermissions();
      // debugPrint('LocationService: Permission state: ${perm.name}');
      // if (perm != LocationPermissionState.granted) {
      //   debugPrint(
      //     'LocationService: Shit, permission not granted, returning null',
      //   );
      //   return null;
      // }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (e) {
      debugPrint('LocationService: Error getting location: $e');
      rethrow;
    }
  }

  @override
  Stream<Position> getPositionStream({
    int intervalDurationSeconds = 5,
    int distanceFilterMeters = 10,
  }) {
    final locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilterMeters,
      timeLimit: Duration(seconds: intervalDurationSeconds),
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}
