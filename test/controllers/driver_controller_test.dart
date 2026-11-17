import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/core/location/location_permission.dart';
import 'package:nex_ride_app/core/location/location_service.dart';
import 'package:nex_ride_app/core/websocket/websocket_events.dart';
import 'package:nex_ride_app/core/websocket/websocket_manager.dart';
import 'package:nex_ride_app/features/drivers/domain/entities/driver_entity.dart';
import 'package:nex_ride_app/features/drivers/domain/repositories/driver_repository.dart';
import 'package:nex_ride_app/features/drivers/presentation/controllers/driver_controller.dart';
import 'package:nex_ride_app/features/offers/domain/entities/offer_entity.dart';
import 'package:nex_ride_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:nex_ride_app/features/rides/domain/entities/ride_entity.dart';
import 'package:nex_ride_app/features/rides/domain/repositories/ride_repository.dart';

class MockDriverRepo implements DriverRepository {
  bool online = false;

  @override
  Future<DriverEntity> getProfile() async {
    return DriverEntity(
      uid: 'd1',
      vehicle: const VehicleEntity(
        make: 'Toyota',
        model: 'Corolla',
        color: 'White',
        registrationNumber: 'LEA-1234',
        category: 'STANDARD',
      ),
      verificationStatus: 'VERIFIED',
      availabilityStatus: online ? 'AVAILABLE' : 'OFFLINE',
      rating: 4.8,
      totalRides: 20,
    );
  }

  @override
  Future<void> goOnline() async {
    online = true;
  }

  @override
  Future<void> goOffline() async {
    online = false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockRideRepo implements RideRepository {
  @override
  Future<RideEntity?> getCurrentRide({bool asDriver = false}) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockOfferRepo implements OfferRepository {
  OfferEntity? lastOffer;

  @override
  Future<OfferEntity> submitOffer({
    required String rideId,
    required int offeredFare,
  }) async {
    lastOffer = OfferEntity(
      offerId: 'off_1',
      rideId: rideId,
      driverUid: 'd1',
      driverName: 'Driver',
      driverRating: 5.0,
      vehicleDetails: const VehicleEntity(
        make: 'Toyota',
        model: 'Corolla',
        color: 'White',
        registrationNumber: 'LEA-1234',
        category: 'STANDARD',
      ),
      offeredFare: offeredFare,
      currency: 'PKR',
      status: 'PENDING',
      createdAt: DateTime.now(),
    );
    return lastOffer!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockLocService implements LocationService {
  LocationPermissionState permissionState = LocationPermissionState.granted;

  @override
  Future<LocationPermissionState> checkPermissions() async => permissionState;

  @override
  Future<Position?> getCurrentPosition() async => null;

  @override
  Stream<Position> getPositionStream({
    int intervalDurationSeconds = 5,
    int distanceFilterMeters = 10,
  }) => const Stream.empty();
}

class MockWsManager implements WebSocketManager {
  @override
  WsConnectionState state = WsConnectionState.connected;

  @override
  Stream<WsConnectionState> get stateStream => const Stream.empty();

  @override
  Stream<WsMessage> get messageStream => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DriverController tests', () {
    late MockDriverRepo mockDriver;
    late MockRideRepo mockRide;
    late MockOfferRepo mockOffer;
    late MockLocService mockLoc;
    late MockWsManager mockWs;
    late DriverController controller;

    setUp(() {
      Get.testMode = true;
      mockDriver = MockDriverRepo();
      mockRide = MockRideRepo();
      mockOffer = MockOfferRepo();
      mockLoc = MockLocService();
      mockWs = MockWsManager();

      controller = DriverController(
        driverRepository: mockDriver,
        rideRepository: mockRide,
        offerRepository: mockOffer,
        locationService: mockLoc,
        webSocketManager: mockWs,
      );
    });

    test('fetches profile and initializes offline', () async {
      await controller.fetchDriverProfile();

      expect(controller.driverProfile.value?.vehicle.make, 'Toyota');
      expect(controller.isOnline.value, isFalse);
    });

    test('toggleOnline toggles availability', () async {
      await controller.toggleOnline();
      expect(controller.isOnline.value, isTrue);

      await controller.toggleOnline();
      expect(controller.isOnline.value, isFalse);
    });

    test('does not go online when location access is unavailable', () async {
      mockLoc.permissionState = LocationPermissionState.serviceDisabled;

      await controller.toggleOnline();

      expect(mockDriver.online, isFalse);
      expect(controller.isOnline.value, isFalse);
    });

    test(
      'submitOffer sends counteroffer and stores mySubmittedOffer',
      () async {
        final ride = RideEntity(
          rideId: 'r1',
          quoteId: 'q1',
          riderUid: 'rider1',
          pickup: const RideLocation(
            address: 'A',
            latitude: 31.5,
            longitude: 74.3,
          ),
          destination: const RideLocation(
            address: 'B',
            latitude: 31.4,
            longitude: 74.2,
          ),
          vehicleCategory: 'STANDARD',
          distanceMeters: 5000,
          durationSeconds: 900,
          currency: 'PKR',
          recommendedFare: 300,
          minimumAllowedFare: 270,
          maximumAllowedFare: 450,
          riderProposedFare: 290,
          status: AppConstants.statusSearching,
          createdAt: DateTime.now(),
        );

        await controller.submitOffer(ride, 350);

        expect(controller.mySubmittedOffer.value?.offeredFare, 350);
        expect(mockOffer.lastOffer?.offeredFare, 350);
      },
    );
  });
}
