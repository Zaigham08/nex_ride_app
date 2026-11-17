import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as location_plugin;

enum LocationPermissionState { granted, denied, deniedForever, serviceDisabled }

class LocationPermissionHandler {
  static Future<LocationPermissionState> checkAndRequestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    debugPrint('LocationPermissionHandler: Current permission: $permission');
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return LocationPermissionState.denied;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('LocationPermissionHandler: Permission denied forever');
      return LocationPermissionState.deniedForever;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    debugPrint(
      'LocationPermissionHandler: Location service enabled: $serviceEnabled',
    );
    if (serviceEnabled) {
      return LocationPermissionState.granted;
    }

    if (defaultTargetPlatform != TargetPlatform.android) {
      return LocationPermissionState.serviceDisabled;
    }

    try {
      final enabled = await location_plugin.Location.instance.requestService();
      debugPrint(
        'LocationPermissionHandler: User accepted location request: $enabled',
      );
      // if (!enabled || !await Geolocator.isLocationServiceEnabled()) {
      if (!enabled) {
        return LocationPermissionState.serviceDisabled;
      }
      return LocationPermissionState.granted;
    } on PlatformException catch (error) {
      if (error.code == 'SERVICE_STATUS_DISABLED') {
        debugPrint(
          'LocationPermissionHandler: Native location request unavailable',
        );
        return LocationPermissionState.serviceDisabled;
      }
      rethrow;
    }
  }

  static Future<bool> openAppSettings() => Geolocator.openAppSettings();
  static Future<bool> openLocationSettings() =>
      Geolocator.openLocationSettings();
}
