import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/features/rides/domain/entities/ride_entity.dart';
import 'package:nex_ride_app/features/rides/domain/repositories/ride_repository.dart';
import 'package:nex_ride_app/features/rides/presentation/controllers/ride_history_controller.dart';

class FakeRideRepo implements RideRepository {
  final List<RideEntity> _rides;
  bool shouldThrow;

  FakeRideRepo(this._rides, {this.shouldThrow = false});

  RideEntity _searchingRide(String id) => RideEntity(
        rideId: id,
        quoteId: 'q$id',
        riderUid: 'u1',
        pickup: const RideLocation(address: 'A', latitude: 31.5, longitude: 74.3),
        destination: const RideLocation(address: 'B', latitude: 31.4, longitude: 74.2),
        vehicleCategory: 'STANDARD',
        distanceMeters: 5000,
        durationSeconds: 900,
        currency: 'PKR',
        recommendedFare: 300,
        minimumAllowedFare: 270,
        maximumAllowedFare: 450,
        riderProposedFare: 300,
        status: AppConstants.statusSearching,
        createdAt: DateTime.now(),
      );

  @override
  Future<List<RideEntity>> getRides({
    bool asDriver = false,
    int limit = 20,
    int offset = 0,
  }) async {
    if (shouldThrow) throw Exception('Network error');
    final end = (offset + limit).clamp(0, _rides.length);
    return _rides.sublist(offset, end);
  }

  @override
  Future<RideEntity?> getCurrentRide({bool asDriver = false}) async => null;

  @override
  Future<RideEntity> createRide({required String quoteId, required int proposedFare}) async =>
      _searchingRide('new');

  @override
  Future<RideEntity> cancelRide(String rideId, {String? reason}) async =>
      _searchingRide(rideId);

  @override
  Future<RideEntity> getRideById(String rideId) async => _searchingRide(rideId);

  @override
  Future<RideEntity> markArriving(String rideId) async => _searchingRide(rideId);

  @override
  Future<RideEntity> markArrived(String rideId) async => _searchingRide(rideId);

  @override
  Future<RideEntity> startRide(String rideId) async => _searchingRide(rideId);

  @override
  Future<RideEntity> completeRide(String rideId) async => _searchingRide(rideId);
}

List<RideEntity> _buildRides(int count) {
  return List.generate(
    count,
    (i) => RideEntity(
      rideId: 'ride_$i',
      quoteId: 'quote_$i',
      riderUid: 'u1',
      pickup: const RideLocation(address: 'Airport', latitude: 31.52, longitude: 74.40),
      destination: const RideLocation(address: 'Mall', latitude: 31.47, longitude: 74.27),
      vehicleCategory: 'STANDARD',
      distanceMeters: 10000,
      durationSeconds: 1200,
      currency: 'PKR',
      recommendedFare: 400,
      minimumAllowedFare: 360,
      maximumAllowedFare: 600,
      riderProposedFare: 400,
      status: AppConstants.statusCompleted,
      createdAt: DateTime.now().subtract(Duration(hours: i)),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RideHistoryController tests', () {
    setUp(() {
      Get.testMode = true;
    });

    test('loads rides on init', () async {
      final rides = _buildRides(5);
      final repo = FakeRideRepo(rides);
      final ctrl = RideHistoryController(rideRepository: repo);
      ctrl.onInit(); // triggers fetchRides internally

      await Future.delayed(Duration.zero); // allow async to complete

      expect(ctrl.rides.length, 5);
      expect(ctrl.isLoading.value, isFalse);
      expect(ctrl.errorMessage.value, isEmpty);
    });

    test('hasMore is false when fewer than limit returned', () async {
      final rides = _buildRides(3);
      final repo = FakeRideRepo(rides);
      final ctrl = RideHistoryController(rideRepository: repo);
      await ctrl.fetchRides();

      expect(ctrl.hasMore.value, isFalse);
    });

    test('hasMore is true when full page returned', () async {
      final rides = _buildRides(20);
      final repo = FakeRideRepo(rides);
      final ctrl = RideHistoryController(rideRepository: repo);
      await ctrl.fetchRides();

      expect(ctrl.hasMore.value, isTrue);
    });

    test('refresh resets list to new results', () async {
      final rides = _buildRides(5);
      final repo = FakeRideRepo(rides);
      final ctrl = RideHistoryController(rideRepository: repo);
      await ctrl.fetchRides();
      expect(ctrl.rides.length, 5);

      await ctrl.fetchRides(refresh: true);
      expect(ctrl.rides.length, 5);
    });

    test('sets errorMessage on network failure', () async {
      final repo = FakeRideRepo([], shouldThrow: true);
      final ctrl = RideHistoryController(rideRepository: repo);
      await ctrl.fetchRides();

      expect(ctrl.rides, isEmpty);
      expect(ctrl.errorMessage.value, isNotEmpty);
      expect(ctrl.isLoading.value, isFalse);
    });

    test('empty repository returns no rides', () async {
      final repo = FakeRideRepo([]);
      final ctrl = RideHistoryController(rideRepository: repo);
      await ctrl.fetchRides();

      expect(ctrl.rides, isEmpty);
      expect(ctrl.hasMore.value, isFalse);
    });
  });
}
