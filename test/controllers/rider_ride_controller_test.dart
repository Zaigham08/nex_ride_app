import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:nex_ride_app/core/location/location_permission.dart';
import 'package:nex_ride_app/core/location/location_service.dart';
import 'package:nex_ride_app/core/websocket/websocket_events.dart';
import 'package:nex_ride_app/core/websocket/websocket_manager.dart';
import 'package:nex_ride_app/features/drivers/domain/entities/driver_entity.dart';
import 'package:nex_ride_app/features/locations/domain/entities/location_entity.dart';
import 'package:nex_ride_app/features/locations/domain/entities/route_entity.dart';
import 'package:nex_ride_app/features/locations/domain/repositories/location_repository.dart';
import 'package:nex_ride_app/features/offers/domain/entities/offer_entity.dart';
import 'package:nex_ride_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:nex_ride_app/features/pricing/domain/entities/fare_quote_entity.dart';
import 'package:nex_ride_app/features/pricing/domain/repositories/pricing_repository.dart';
import 'package:nex_ride_app/features/rides/domain/entities/ride_entity.dart';
import 'package:nex_ride_app/features/rides/domain/repositories/ride_repository.dart';
import 'package:nex_ride_app/features/rides/presentation/controllers/rider_ride_controller.dart';

// ─── Fakes ───────────────────────────────────────────────────────────────────

final _pickup = const LocationEntity(
  title: 'Airport',
  address: 'Allama Iqbal International Airport',
  latitude: 31.5216,
  longitude: 74.4036,
);

final _dest = const LocationEntity(
  title: 'Mall',
  address: 'Packages Mall',
  latitude: 31.4697,
  longitude: 74.2728,
);

class FakeLocationRepo implements LocationRepository {
  @override
  Future<LocationEntity> reverseGeocode({required double lat, required double lon}) async =>
      _pickup;

  @override
  Future<List<LocationEntity>> autocomplete({
    required String text,
    double? biasLat,
    double? biasLon,
    int limit = 5,
  }) async => [_pickup, _dest];

  @override
  Future<List<LocationEntity>> geocode({required String text, int limit = 5}) async =>
      [_pickup];

  @override
  Future<RouteEntity> calculateRoute({
    required LatLng pickup,
    required LatLng destination,
    String mode = 'drive',
  }) async {
    return const RouteEntity(
      distanceMeters: 10500,
      distanceKm: 10.5,
      durationSeconds: 1200,
      durationMinutes: 20,
      polylinePoints: [],
    );
  }
}

class FakePricingRepo implements PricingRepository {
  bool shouldThrow = false;

  @override
  Future<FareQuoteEntity> getFareQuote({
    required LatLng pickup,
    required LatLng destination,
    String? pickupAddress,
    String? destinationAddress,
    String vehicleCategory = 'STANDARD',
  }) async {
    if (shouldThrow) throw Exception('Pricing service unavailable');
    return FareQuoteEntity(
      quoteId: 'q1',
      riderUid: 'u1',
      pickupAddress: pickupAddress ?? 'Pickup',
      pickup: pickup,
      destinationAddress: destinationAddress ?? 'Destination',
      destination: destination,
      vehicleCategory: vehicleCategory,
      route: const RouteEntity(
        distanceMeters: 10500,
        distanceKm: 10.5,
        durationSeconds: 1200,
        durationMinutes: 20,
        polylinePoints: [],
      ),
      pricing: const FarePricingDetails(
        currency: 'PKR',
        recommendedFare: 400,
        minimumAllowedFare: 360,
        maximumAllowedFare: 600,
        adjustmentStep: 10,
      ),
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
  }
}

class FakeRideRepo implements RideRepository {
  RideEntity? activeRide;

  RideEntity _make(String status, {int fare = 400}) => RideEntity(
        rideId: 'r1',
        quoteId: 'q1',
        riderUid: 'u1',
        pickup: const RideLocation(address: 'Airport', latitude: 31.52, longitude: 74.40),
        destination: const RideLocation(address: 'Mall', latitude: 31.47, longitude: 74.27),
        vehicleCategory: 'STANDARD',
        distanceMeters: 10500,
        durationSeconds: 1200,
        currency: 'PKR',
        recommendedFare: 400,
        minimumAllowedFare: 360,
        maximumAllowedFare: 600,
        riderProposedFare: fare,
        status: status,
        createdAt: DateTime.now(),
      );

  @override
  Future<RideEntity> createRide({required String quoteId, required int proposedFare}) async {
    activeRide = _make('SEARCHING', fare: proposedFare);
    return activeRide!;
  }

  @override
  Future<RideEntity?> getCurrentRide({bool asDriver = false}) async => activeRide;

  @override
  Future<List<RideEntity>> getRides({bool asDriver = false, int limit = 20, int offset = 0}) async =>
      activeRide != null ? [activeRide!] : [];

  @override
  Future<RideEntity> cancelRide(String rideId, {String? reason}) async {
    activeRide = _make('CANCELLED');
    return activeRide!;
  }

  @override
  Future<RideEntity> getRideById(String rideId) async => _make('SEARCHING');

  @override
  Future<RideEntity> markArriving(String rideId) async => _make('DRIVER_ARRIVING');

  @override
  Future<RideEntity> markArrived(String rideId) async => _make('DRIVER_ARRIVED');

  @override
  Future<RideEntity> startRide(String rideId) async => _make('IN_PROGRESS');

  @override
  Future<RideEntity> completeRide(String rideId) async => _make('COMPLETED');
}

class FakeOfferRepo implements OfferRepository {
  List<OfferEntity> offers = [];

  OfferEntity _makeOffer({String status = 'PENDING', int fare = 380}) => OfferEntity(
        offerId: 'o1',
        rideId: 'r1',
        driverUid: 'd1',
        driverName: 'Ali Driver',
        driverRating: 4.7,
        vehicleDetails: const VehicleEntity(
          make: 'Toyota',
          model: 'Corolla',
          color: 'White',
          registrationNumber: 'LEA-123',
          category: 'STANDARD',
        ),
        offeredFare: fare,
        currency: 'PKR',
        status: status,
        createdAt: DateTime.now(),
      );

  @override
  Future<List<OfferEntity>> getOffers(String rideId) async => offers;

  @override
  Future<OfferEntity> acceptOffer({required String rideId, required String offerId}) async {
    final idx = offers.indexWhere((o) => o.offerId == offerId);
    if (idx >= 0) {
      final o = offers[idx];
      offers[idx] = OfferEntity(
        offerId: o.offerId,
        rideId: o.rideId,
        driverUid: o.driverUid,
        driverName: o.driverName,
        driverRating: o.driverRating,
        vehicleDetails: o.vehicleDetails,
        offeredFare: o.offeredFare,
        currency: o.currency,
        status: 'ACCEPTED',
        createdAt: o.createdAt,
      );
      return offers[idx];
    }
    return _makeOffer(status: 'ACCEPTED');
  }

  @override
  Future<OfferEntity> rejectOffer({required String rideId, required String offerId}) async =>
      _makeOffer(status: 'REJECTED');

  @override
  Future<OfferEntity> withdrawOffer({required String rideId, required String offerId}) async =>
      _makeOffer(status: 'WITHDRAWN');

  @override
  Future<OfferEntity> submitOffer({required String rideId, required int offeredFare}) async =>
      _makeOffer(fare: offeredFare);
}

class FakeLocationService implements LocationService {
  @override
  Future<LocationPermissionState> checkPermissions() async => LocationPermissionState.granted;

  @override
  Future<Position?> getCurrentPosition() async => null;

  @override
  Stream<Position> getPositionStream({
    int intervalDurationSeconds = 5,
    int distanceFilterMeters = 10,
  }) => const Stream.empty();
}

class FakeWsManager implements WebSocketManager {
  @override
  WsConnectionState state = WsConnectionState.connected;

  @override
  Stream<WsConnectionState> get stateStream => const Stream.empty();

  @override
  Stream<WsMessage> get messageStream => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

RiderRideController _makeController({
  FakeLocationRepo? locRepo,
  FakePricingRepo? pricingRepo,
  FakeRideRepo? rideRepo,
  FakeOfferRepo? offerRepo,
}) {
  Get.testMode = true;
  return RiderRideController(
    locationRepository: locRepo ?? FakeLocationRepo(),
    pricingRepository: pricingRepo ?? FakePricingRepo(),
    rideRepository: rideRepo ?? FakeRideRepo(),
    offerRepository: offerRepo ?? FakeOfferRepo(),
    locationService: FakeLocationService(),
    webSocketManager: FakeWsManager(),
  );
}

// ─── Tests ───────────────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RiderRideController — fare quote', () {
    test('requestFareQuote populates currentQuote and sets proposedFare', () async {
      final ctrl = _makeController();

      ctrl.pickupLocation.value = _pickup;
      ctrl.destinationLocation.value = _dest;

      await ctrl.requestFareQuote();

      expect(ctrl.currentQuote.value, isNotNull);
      expect(ctrl.currentQuote.value!.quoteId, 'q1');
      expect(ctrl.proposedFare.value, 400); // recommended fare
      expect(ctrl.isLoadingQuote.value, isFalse);
    });

    test('requestFareQuote sets errorMessage on failure', () async {
      final badPricing = FakePricingRepo()..shouldThrow = true;
      final ctrl = _makeController(pricingRepo: badPricing);

      ctrl.pickupLocation.value = _pickup;
      ctrl.destinationLocation.value = _dest;

      await ctrl.requestFareQuote();

      expect(ctrl.currentQuote.value, isNull);
      expect(ctrl.errorMessage.value, isNotEmpty);
      expect(ctrl.isLoadingQuote.value, isFalse);
    });

    test('requestFareQuote is a no-op when locations are null', () async {
      final ctrl = _makeController();
      await ctrl.requestFareQuote();
      expect(ctrl.currentQuote.value, isNull);
    });
  });

  group('RiderRideController — fare adjustment', () {
    late RiderRideController ctrl;
    late FakePricingRepo pricingRepo;

    setUp(() async {
      pricingRepo = FakePricingRepo();
      ctrl = _makeController(pricingRepo: pricingRepo);
      ctrl.pickupLocation.value = _pickup;
      ctrl.destinationLocation.value = _dest;
      await ctrl.requestFareQuote();
    });

    test('adjustFare updates proposedFare within bounds', () {
      ctrl.adjustFare(500);
      expect(ctrl.proposedFare.value, 500);
    });

    test('adjustFare ignores fare below minimum', () {
      ctrl.adjustFare(100); // below min 360
      expect(ctrl.proposedFare.value, 400); // unchanged
    });

    test('adjustFare ignores fare above maximum', () {
      ctrl.adjustFare(999); // above max 600
      expect(ctrl.proposedFare.value, 400); // unchanged
    });

    test('adjustFare accepts boundary minimum exactly', () {
      ctrl.adjustFare(360);
      expect(ctrl.proposedFare.value, 360);
    });

    test('adjustFare accepts boundary maximum exactly', () {
      ctrl.adjustFare(600);
      expect(ctrl.proposedFare.value, 600);
    });
  });

  group('RiderRideController — requestRide', () {
    test('requestRide creates ride and sets activeRide', () async {
      final pricingRepo = FakePricingRepo();
      final rideRepo = FakeRideRepo();
      final ctrl = _makeController(pricingRepo: pricingRepo, rideRepo: rideRepo);

      ctrl.pickupLocation.value = _pickup;
      ctrl.destinationLocation.value = _dest;
      await ctrl.requestFareQuote();
      await ctrl.requestRide();

      expect(ctrl.activeRide.value, isNotNull);
      expect(ctrl.activeRide.value!.rideId, 'r1');
      expect(ctrl.activeRide.value!.isSearching, isTrue);
      expect(ctrl.isSubmittingRide.value, isFalse);
    });

    test('requestRide is a no-op without a quote', () async {
      final ctrl = _makeController();
      await ctrl.requestRide();
      expect(ctrl.activeRide.value, isNull);
    });
  });

  group('RiderRideController — offers', () {
    late RiderRideController ctrl;
    late FakeOfferRepo offerRepo;
    late FakeRideRepo rideRepo;

    setUp(() async {
      offerRepo = FakeOfferRepo();
      rideRepo = FakeRideRepo();
      final pricingRepo = FakePricingRepo();

      ctrl = _makeController(
        pricingRepo: pricingRepo,
        rideRepo: rideRepo,
        offerRepo: offerRepo,
      );

      ctrl.pickupLocation.value = _pickup;
      ctrl.destinationLocation.value = _dest;
      await ctrl.requestFareQuote();
      await ctrl.requestRide();

      // Seed a pending offer
      offerRepo.offers = [
        OfferEntity(
          offerId: 'o1',
          rideId: 'r1',
          driverUid: 'd1',
          driverName: 'Ali',
          driverRating: 4.8,
          vehicleDetails: const VehicleEntity(
            make: 'Toyota',
            model: 'Corolla',
            color: 'White',
            registrationNumber: 'LEA-123',
            category: 'STANDARD',
          ),
          offeredFare: 380,
          currency: 'PKR',
          status: 'PENDING',
          createdAt: DateTime.now(),
        ),
      ];
    });

    test('fetchOffers loads offers into incomingOffers', () async {
      await ctrl.fetchOffers();
      expect(ctrl.incomingOffers.length, 1);
      expect(ctrl.incomingOffers.first.offeredFare, 380);
    });

    test('rejectOffer removes offer from incomingOffers', () async {
      await ctrl.fetchOffers();
      final offer = ctrl.incomingOffers.first;
      await ctrl.rejectOffer(offer);
      expect(ctrl.incomingOffers, isEmpty);
    });

    test('cancelActiveRide clears activeRide and offers', () async {
      await ctrl.fetchOffers();
      expect(ctrl.incomingOffers.isNotEmpty, isTrue);

      await ctrl.cancelActiveRide(reason: 'Changed my mind');

      expect(ctrl.activeRide.value, isNull);
      expect(ctrl.incomingOffers, isEmpty);
    });
  });

  group('RiderRideController — resetRideSelection', () {
    test('resetRideSelection clears all ride state', () async {
      final ctrl = _makeController();
      ctrl.pickupLocation.value = _pickup;
      ctrl.destinationLocation.value = _dest;

      ctrl.resetRideSelection();

      expect(ctrl.pickupLocation.value, isNull);
      expect(ctrl.destinationLocation.value, isNull);
      expect(ctrl.routeEntity.value, isNull);
      expect(ctrl.currentQuote.value, isNull);
      expect(ctrl.activeRide.value, isNull);
      expect(ctrl.incomingOffers, isEmpty);
    });
  });
}
