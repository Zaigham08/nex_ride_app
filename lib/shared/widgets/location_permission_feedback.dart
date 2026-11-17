import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/location/location_permission.dart';

String? locationPermissionMessage(LocationPermissionState permission) {
  return switch (permission) {
    LocationPermissionState.serviceDisabled =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? 'Enable Location Services in Settings > Privacy & Security > Location Services, then return to NexRide.'
          : 'Device location is off. Turn it on and try again.',
    LocationPermissionState.deniedForever =>
      'Location access is blocked. Allow it in app settings, then try again.',
    LocationPermissionState.denied =>
      'Allow location access when prompted, then try again.',
    LocationPermissionState.granted => null,
  };
}

TextButton? locationPermissionSettingsAction(
  LocationPermissionState permission,
) {
  if (permission == LocationPermissionState.deniedForever) {
    return TextButton(
      onPressed: () => LocationPermissionHandler.openAppSettings(),
      child: const Text('Settings'),
    );
  }

  if (permission == LocationPermissionState.serviceDisabled &&
      defaultTargetPlatform != TargetPlatform.iOS) {
    return TextButton(
      onPressed: () => LocationPermissionHandler.openLocationSettings(),
      child: const Text('Settings'),
    );
  }

  return null;
}
