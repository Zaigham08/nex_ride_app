import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/location/location_permission.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/websocket/websocket_events.dart';
import '../../../../core/websocket/websocket_manager.dart';
import '../../../../shared/widgets/location_permission_feedback.dart';
import '../../../locations/domain/entities/location_entity.dart';
import '../../../locations/domain/entities/route_entity.dart';
import '../../../locations/domain/repositories/location_repository.dart';
import '../../../offers/domain/entities/offer_entity.dart';
import '../../../offers/domain/repositories/offer_repository.dart';
import '../../../pricing/domain/entities/fare_quote_entity.dart';
import '../../../pricing/domain/repositories/pricing_repository.dart';
import '../../domain/entities/ride_entity.dart';
import '../../domain/repositories/ride_repository.dart';

class RiderRideController extends GetxController {
  final LocationRepository _locationRepository;
  final PricingRepository _pricingRepository;
  final RideRepository _rideRepository;
  final OfferRepository _offerRepository;
  final LocationService _locationService;
  final WebSocketManager _webSocketManager;

  RiderRideController({
    required this._locationRepository,
    required this._pricingRepository,
    required this._rideRepository,
    required this._offerRepository,
    required this._locationService,
    required this._webSocketManager,
  });

  // Locations & Map State
  final currentPosition = Rxn<LatLng>();
  final pickupLocation = Rxn<LocationEntity>();
  final destinationLocation = Rxn<LocationEntity>();
  final routeEntity = Rxn<RouteEntity>();

  // Vehicle Category & Pricing State
  final selectedCategory = AppConstants.categoryStandard.obs;
  final currentQuote = Rxn<FareQuoteEntity>();
  final proposedFare = 0.obs;

  // Active Ride & Offers State
  final activeRide = Rxn<RideEntity>();
  final incomingOffers = <OfferEntity>[].obs;
  final driverLivePosition = Rxn<LatLng>();

  // UI Loaders & Errors
  final isLoadingLocation = false.obs;
  final isCalculatingRoute = false.obs;
  final isLoadingQuote = false.obs;
  final isSubmittingRide = false.obs;
  final isAcceptingOffer = false.obs;
  final errorMessage = ''.obs;

  StreamSubscription? _wsSubscription;
  final mapController = MapController();

  @override
  void onInit() {
    super.onInit();
    initCurrentLocation();
    _subscribeToWebSocketEvents();
    checkForActiveRide();
  }

  @override
  void onClose() {
    _wsSubscription?.cancel();
    super.onClose();
  }

  Future<LatLng?> initCurrentLocation({
    bool setPickup = true,
    bool recenterMap = true,
  }) async {
    isLoadingLocation.value = true;
    try {
      final permission = await _locationService.checkPermissions();
      if (permission != LocationPermissionState.granted) {
        final message = locationPermissionMessage(permission);
        if (Get.context != null && message != null) {
          Get.snackbar(
            'Location Unavailable',
            message,
            mainButton: locationPermissionSettingsAction(permission),
            backgroundColor: Colors.black87,
            colorText: Colors.white,
          );
        }
        return null;
      }

      final pos = await _locationService.getCurrentPosition();
      debugPrint('RiderRideController: Current position: $pos');
      if (pos == null) return null;

      final latLng = LatLng(pos.latitude, pos.longitude);
      currentPosition.value = latLng;

      if (recenterMap) {
        mapController.move(latLng, 15.0);
      }

      if (pickupLocation.value == null && setPickup) {
        final loc = await _locationRepository.reverseGeocode(
          lat: pos.latitude,
          lon: pos.longitude,
        );
        pickupLocation.value = loc;
      }

      return latLng;
    } catch (e) {
      debugPrint('RiderRideController: Location error: $e');
      return null;
    } finally {
      isLoadingLocation.value = false;
    }
  }

  Future<void> checkForActiveRide() async {
    try {
      final ride = await _rideRepository.getCurrentRide(asDriver: false);
      if (ride != null && ride.isActive) {
        activeRide.value = ride;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Get.key.currentState != null) {
            if (ride.isSearching) {
              fetchOffers();
              Get.toNamed(AppRoutes.rideNegotiation);
            } else {
              Get.toNamed(AppRoutes.activeRide);
            }
          }
        });
      }
    } catch (e) {
      debugPrint('RiderRideController: checkForActiveRide note: $e');
    }
  }

  void _subscribeToWebSocketEvents() {
    _wsSubscription = _webSocketManager.messageStream.listen((msg) {
      debugPrint('RiderRideController: Handling socket event: ${msg.event}');

      if (msg.event == WebSocketEvents.rideNewOffer) {
        fetchOffers();
      } else if (msg.event == WebSocketEvents.rideOfferAccepted) {
        _onOfferAcceptedEvent(msg.data);
      } else if (msg.event == WebSocketEvents.rideDriverLocation) {
        _onDriverLocationUpdate(msg.data);
      } else if (msg.event == WebSocketEvents.rideStatusUpdated) {
        _onRideStatusUpdated(msg.data);
      }
    });
  }

  void _onDriverLocationUpdate(dynamic data) {
    if (data is Map<String, dynamic>) {
      final lat = (data['latitude'] as num?)?.toDouble();
      final lon = (data['longitude'] as num?)?.toDouble();
      if (lat != null && lon != null) {
        driverLivePosition.value = LatLng(lat, lon);
      }
    }
  }

  void _onRideStatusUpdated(dynamic data) {
    final rideId = activeRide.value?.rideId;
    if (rideId != null) {
      _refreshRideStatus(rideId);
    }
  }

  void _onOfferAcceptedEvent(dynamic data) {
    final rideId = activeRide.value?.rideId;
    if (rideId != null) {
      _refreshRideStatus(rideId);
      Get.offNamed(AppRoutes.activeRide);
    }
  }

  Future<void> _refreshRideStatus(String rideId) async {
    try {
      final ride = await _rideRepository.getRideById(rideId);
      activeRide.value = ride;

      if (ride.isCompleted || ride.isCancelled || ride.isExpired) {
        // Ride ended
        if (Get.context != null) {
          Get.snackbar(
            'Ride Update',
            'Ride status: ${ride.status}',
            backgroundColor: Colors.black87,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      debugPrint('RiderRideController: Error refreshing ride: $e');
    }
  }

  void selectPickup(LocationEntity location) {
    pickupLocation.value = location;
    _checkAndCalculateRoute();
  }

  void selectDestination(LocationEntity location) {
    destinationLocation.value = location;
    _checkAndCalculateRoute();
  }

  void onMapTapped(LatLng point) async {
    // If destination is null, set destination; else update pickup
    try {
      final loc = await _locationRepository.reverseGeocode(
        lat: point.latitude,
        lon: point.longitude,
      );
      if (pickupLocation.value == null) {
        pickupLocation.value = loc;
      } else {
        destinationLocation.value = loc;
      }
      _checkAndCalculateRoute();
    } catch (e) {
      debugPrint('RiderRideController: Reverse geocode tap error: $e');
    }
  }

  void selectVehicleCategory(String category) {
    selectedCategory.value = category;
    if (pickupLocation.value != null && destinationLocation.value != null) {
      requestFareQuote();
    }
  }

  Future<void> _checkAndCalculateRoute() async {
    final pickup = pickupLocation.value;
    final dest = destinationLocation.value;

    if (pickup == null || dest == null) return;

    isCalculatingRoute.value = true;
    try {
      final route = await _locationRepository.calculateRoute(
        pickup: pickup.latLng,
        destination: dest.latLng,
      );
      routeEntity.value = route;
      await requestFareQuote();
    } catch (e) {
      debugPrint('RiderRideController: Route calculation error: $e');
    } finally {
      isCalculatingRoute.value = false;
    }
  }

  Future<void> requestFareQuote() async {
    final pickup = pickupLocation.value;
    final dest = destinationLocation.value;

    if (pickup == null || dest == null) return;

    isLoadingQuote.value = true;
    errorMessage.value = '';

    try {
      final quote = await _pricingRepository.getFareQuote(
        pickup: pickup.latLng,
        destination: dest.latLng,
        pickupAddress: pickup.address,
        destinationAddress: dest.address,
        vehicleCategory: selectedCategory.value,
      );
      currentQuote.value = quote;
      proposedFare.value = quote.pricing.recommendedFare;
    } catch (e) {
      _handleError(e);
    } finally {
      isLoadingQuote.value = false;
    }
  }

  void adjustFare(int newFare) {
    final quote = currentQuote.value;
    if (quote == null) return;

    if (newFare >= quote.pricing.minimumAllowedFare &&
        newFare <= quote.pricing.maximumAllowedFare) {
      proposedFare.value = newFare;
    }
  }

  Future<void> requestRide() async {
    final quote = currentQuote.value;
    if (quote == null) {
      if (Get.context != null) {
        Get.snackbar('Error', 'Please generate a fare quote first');
      }
      return;
    }

    if (quote.isExpired) {
      if (Get.context != null) {
        Get.snackbar('Quote Expired', 'Refreshing fare quote...');
      }
      await requestFareQuote();
      return;
    }

    isSubmittingRide.value = true;
    errorMessage.value = '';

    try {
      final ride = await _rideRepository.createRide(
        quoteId: quote.quoteId,
        proposedFare: proposedFare.value,
      );
      activeRide.value = ride;
      incomingOffers.clear();

      Get.toNamed(AppRoutes.rideNegotiation);
      fetchOffers();
    } catch (e) {
      _handleError(e);
    } finally {
      isSubmittingRide.value = false;
    }
  }

  Future<void> fetchOffers() async {
    final rideId = activeRide.value?.rideId;
    if (rideId == null) return;

    try {
      final offers = await _offerRepository.getOffers(rideId);
      incomingOffers.assignAll(offers);
    } catch (e) {
      debugPrint('RiderRideController: Error fetching offers: $e');
    }
  }

  Future<void> acceptOffer(OfferEntity offer) async {
    final rideId = activeRide.value?.rideId;
    if (rideId == null) return;

    isAcceptingOffer.value = true;
    try {
      await _offerRepository.acceptOffer(
        rideId: rideId,
        offerId: offer.offerId,
      );
      await _refreshRideStatus(rideId);
      Get.offNamed(AppRoutes.activeRide);
    } catch (e) {
      _handleError(e);
    } finally {
      isAcceptingOffer.value = false;
    }
  }

  Future<void> rejectOffer(OfferEntity offer) async {
    final rideId = activeRide.value?.rideId;
    if (rideId == null) return;

    try {
      await _offerRepository.rejectOffer(
        rideId: rideId,
        offerId: offer.offerId,
      );
      incomingOffers.removeWhere((o) => o.offerId == offer.offerId);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> cancelActiveRide({String? reason}) async {
    final rideId = activeRide.value?.rideId;
    if (rideId == null) return;

    try {
      await _rideRepository.cancelRide(rideId, reason: reason);
      activeRide.value = null;
      incomingOffers.clear();
      Get.offAllNamed(AppRoutes.riderHome);
      if (Get.context != null) {
        Get.snackbar(
          'Ride Cancelled',
          'Your ride request has been cancelled.',
          backgroundColor: Colors.black87,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      _handleError(e);
    }
  }

  void resetRideSelection() {
    pickupLocation.value = null;
    destinationLocation.value = null;
    routeEntity.value = null;
    currentQuote.value = null;
    activeRide.value = null;
    incomingOffers.clear();
    initCurrentLocation();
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
      final msg = error?.toString() ?? 'An error occurred';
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
}
