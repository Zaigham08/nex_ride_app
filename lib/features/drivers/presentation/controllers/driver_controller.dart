import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/location/location_permission.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/websocket/websocket_events.dart';
import '../../../../core/websocket/websocket_manager.dart';
import '../../../../shared/widgets/location_permission_feedback.dart';
import '../../../offers/domain/entities/offer_entity.dart';
import '../../../offers/domain/repositories/offer_repository.dart';
import '../../../rides/data/models/ride_model.dart';
import '../../../rides/domain/entities/ride_entity.dart';
import '../../../rides/domain/repositories/ride_repository.dart';
import '../../domain/entities/driver_entity.dart';
import '../../domain/repositories/driver_repository.dart';

class DriverController extends GetxController {
  final DriverRepository _driverRepository;
  final RideRepository _rideRepository;
  final OfferRepository _offerRepository;
  final LocationService _locationService;
  final WebSocketManager _webSocketManager;

  DriverController({
    required this._driverRepository,
    required this._rideRepository,
    required this._offerRepository,
    required this._locationService,
    required this._webSocketManager,
  });

  final driverProfile = Rxn<DriverEntity>();
  final isOnline = false.obs;
  final currentPosition = Rxn<LatLng>();

  // Incoming ride requests from nearby riders
  final availableRideRequests = <RideEntity>[].obs;

  // Selected / Active Ride
  final activeDriverRide = Rxn<RideEntity>();
  final mySubmittedOffer = Rxn<OfferEntity>();

  final isLoading = false.obs;
  final isActionLoading = false.obs;
  final errorMessage = ''.obs;

  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<WsMessage>? _wsSubscription;

  @override
  void onInit() {
    super.onInit();
    fetchDriverProfile();
    _subscribeToWebSocketEvents();
    checkForActiveDriverRide();
  }

  @override
  void onClose() {
    _stopLocationTracking();
    _wsSubscription?.cancel();
    super.onClose();
  }

  Future<void> fetchDriverProfile() async {
    isLoading.value = true;
    try {
      final profile = await _driverRepository.getProfile();
      driverProfile.value = profile;
      isOnline.value = profile.isOnline;

      if (profile.isOnline) {
        _startLocationTracking();
      }
    } catch (e) {
      debugPrint('DriverController: Profile fetch note: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkForActiveDriverRide() async {
    try {
      final ride = await _rideRepository.getCurrentRide(asDriver: true);
      if (ride != null && ride.isActive) {
        activeDriverRide.value = ride;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.key.currentState != null) {
            Get.toNamed(AppRoutes.driverActiveRide);
          }
        });
      }
    } catch (e) {
      debugPrint('DriverController: checkForActiveDriverRide note: $e');
    }
  }

  Future<LatLng?> refreshCurrentLocation() async {
    try {
      final permission = await _locationService.checkPermissions();
      if (permission != LocationPermissionState.granted) {
        _showLocationRequired(permission);
        return null;
      }

      final position = await _locationService.getCurrentPosition();
      if (position == null) return null;

      final location = LatLng(position.latitude, position.longitude);
      currentPosition.value = location;
      return location;
    } catch (e) {
      debugPrint('DriverController: Current location error: $e');
      return null;
    }
  }

  void _subscribeToWebSocketEvents() {
    _wsSubscription = _webSocketManager.messageStream.listen((msg) {
      debugPrint('DriverController: Received WS event: ${msg.event}');

      if (msg.event == WebSocketEvents.rideNewRequest) {
        _onNewRideRequestEvent(msg.data);
      } else if (msg.event == WebSocketEvents.rideOfferAccepted) {
        _onOfferAcceptedEvent(msg.data);
      } else if (msg.event == WebSocketEvents.rideOfferRejected) {
        _onOfferRejectedEvent(msg.data);
      } else if (msg.event == WebSocketEvents.rideStatusUpdated) {
        _onRideStatusUpdated(msg.data);
      }
    });
  }

  void _onNewRideRequestEvent(dynamic data) {
    if (data is Map<String, dynamic>) {
      try {
        final rideModel = RideModel.fromJson(data);
        final rideEntity = rideModel.toEntity();

        // Avoid duplicates
        final index = availableRideRequests.indexWhere(
          (r) => r.rideId == rideEntity.rideId,
        );
        if (index >= 0) {
          availableRideRequests[index] = rideEntity;
        } else {
          availableRideRequests.insert(0, rideEntity);
        }
      } catch (e) {
        debugPrint('DriverController: Error parsing new request: $e');
      }
    }
  }

  void _onOfferAcceptedEvent(dynamic data) async {
    // Rider accepted driver's offer
    if (Get.context != null) {
      Get.snackbar(
        'Offer Accepted!',
        'Rider accepted your offer! Starting journey...',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }

    if (data is Map<String, dynamic> && data['ride_id'] != null) {
      final rideId = data['ride_id'] as String;
      try {
        final ride = await _rideRepository.getRideById(rideId);
        activeDriverRide.value = ride;
        availableRideRequests.removeWhere((r) => r.rideId == rideId);
        Get.toNamed(AppRoutes.driverActiveRide);
      } catch (e) {
        debugPrint('DriverController: Error getting accepted ride: $e');
      }
    }
  }

  void _onOfferRejectedEvent(dynamic data) {
    if (Get.context != null) {
      Get.snackbar(
        'Offer Declined',
        'The rider chose another offer or declined yours.',
        backgroundColor: Colors.black87,
        colorText: Colors.white,
      );
    }
    mySubmittedOffer.value = null;
  }

  void _onRideStatusUpdated(dynamic data) async {
    final rideId = activeDriverRide.value?.rideId;
    if (rideId != null) {
      try {
        final ride = await _rideRepository.getRideById(rideId);
        activeDriverRide.value = ride;
      } catch (e) {
        debugPrint('DriverController: Status refresh error: $e');
      }
    }
  }

  Future<void> toggleOnline() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (isOnline.value) {
        await _driverRepository.goOffline();
        isOnline.value = false;
        _stopLocationTracking();
        availableRideRequests.clear();
      } else {
        final permission = await _locationService.checkPermissions();
        if (permission != LocationPermissionState.granted) {
          _showLocationRequired(permission);
          return;
        }

        await _driverRepository.goOnline();
        isOnline.value = true;
        _startLocationTracking();
      }
    } catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  void _startLocationTracking() {
    _stopLocationTracking();

    _positionSubscription = _locationService
        .getPositionStream(intervalDurationSeconds: 5, distanceFilterMeters: 10)
        .listen(
          (position) {
            currentPosition.value = LatLng(
              position.latitude,
              position.longitude,
            );

            // Broadcast over WebSocket
            _webSocketManager.sendDriverLocation(
              latitude: position.latitude,
              longitude: position.longitude,
              heading: position.heading,
              speed: position.speed,
            );
          },
          onError: (error) {
            debugPrint('DriverController: GPS tracking error: $error');
          },
        );
  }

  void _stopLocationTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  Future<void> registerVehicle({
    required String make,
    required String model,
    required String color,
    required String registrationNumber,
    required String category,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final profile = await _driverRepository.createProfile(
        make: make,
        model: model,
        color: color,
        registrationNumber: registrationNumber,
        category: category,
      );
      driverProfile.value = profile;
      Get.offAllNamed(AppRoutes.driverDashboard);
    } catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitOffer(RideEntity ride, int fareAmount) async {
    isActionLoading.value = true;
    errorMessage.value = '';

    try {
      final offer = await _offerRepository.submitOffer(
        rideId: ride.rideId,
        offeredFare: fareAmount,
      );
      mySubmittedOffer.value = offer;
      if (Get.context != null) {
        Get.snackbar(
          'Offer Sent',
          'Offer of PKR $fareAmount sent to rider. Waiting for decision...',
          backgroundColor: Colors.black87,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      _handleError(e);
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> markArriving() async {
    final rideId = activeDriverRide.value?.rideId;
    if (rideId == null) return;

    isActionLoading.value = true;
    try {
      final updated = await _rideRepository.markArriving(rideId);
      activeDriverRide.value = updated;
    } catch (e) {
      _handleError(e);
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> markArrived() async {
    final rideId = activeDriverRide.value?.rideId;
    if (rideId == null) return;

    isActionLoading.value = true;
    try {
      final updated = await _rideRepository.markArrived(rideId);
      activeDriverRide.value = updated;
    } catch (e) {
      _handleError(e);
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> startTrip() async {
    final rideId = activeDriverRide.value?.rideId;
    if (rideId == null) return;

    isActionLoading.value = true;
    try {
      final updated = await _rideRepository.startRide(rideId);
      activeDriverRide.value = updated;
    } catch (e) {
      _handleError(e);
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> completeTrip() async {
    final rideId = activeDriverRide.value?.rideId;
    if (rideId == null) return;

    isActionLoading.value = true;
    try {
      final updated = await _rideRepository.completeRide(rideId);
      activeDriverRide.value = updated;
      if (Get.context != null) {
        Get.snackbar(
          'Trip Completed!',
          'You completed the ride successfully.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
      Get.offAllNamed(AppRoutes.driverDashboard);
    } catch (e) {
      _handleError(e);
    } finally {
      isActionLoading.value = false;
    }
  }

  void _handleError(dynamic error) {
    if (error is ApiException) {
      errorMessage.value = error.message;
      if (Get.context != null) {
        Get.snackbar(
          'Error',
          error.message,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } else {
      final msg = error?.toString() ?? 'Operation failed';
      errorMessage.value = msg;
      if (Get.context != null) {
        Get.snackbar(
          'Error',
          msg,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }

  void _showLocationRequired(LocationPermissionState permission) {
    final message = locationPermissionMessage(permission);
    if (Get.context == null || message == null) return;

    Get.snackbar(
      'Location Required',
      message,
      mainButton: locationPermissionSettingsAction(permission),
      backgroundColor: Colors.black87,
      colorText: Colors.white,
    );
  }
}
