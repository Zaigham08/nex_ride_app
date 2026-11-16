import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/features/rides/data/datasources/ride_remote_data_source.dart';
import 'package:nex_ride_app/features/rides/data/models/ride_model.dart';
import 'package:nex_ride_app/features/rides/data/repositories/ride_repository_impl.dart';
import 'package:nex_ride_app/features/rides/domain/entities/ride_entity.dart';

class FakeRideRemoteDataSource implements RideRemoteDataSource {
  String currentStatus = AppConstants.statusSearching;

  RideModel _createModel({String? status}) {
    return RideModel(
      rideId: 'ride_123',
      quoteId: 'quote_123',
      riderUid: 'rider_1',
      pickup: const RideLocation(address: 'Airport', latitude: 31.52, longitude: 74.40),
      destination: const RideLocation(address: 'Packages Mall', latitude: 31.47, longitude: 74.35),
      vehicleCategory: 'STANDARD',
      distanceMeters: 10500,
      durationSeconds: 1500,
      currency: 'PKR',
      recommendedFare: 540,
      minimumAllowedFare: 490,
      maximumAllowedFare: 810,
      riderProposedFare: 500,
      status: status ?? currentStatus,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<RideModel> createRide({required String quoteId, required int proposedFare}) async {
    return _createModel();
  }

  @override
  Future<List<RideModel>> getRides({bool asDriver = false, int limit = 20, int offset = 0}) async {
    return [_createModel()];
  }

  @override
  Future<RideModel?> getCurrentRide({bool asDriver = false}) async {
    return _createModel();
  }

  @override
  Future<RideModel> getRideById(String rideId) async => _createModel();

  @override
  Future<RideModel> cancelRide(String rideId, {String? reason}) async {
    currentStatus = AppConstants.statusCancelled;
    return _createModel(status: AppConstants.statusCancelled);
  }

  @override
  Future<RideModel> markArriving(String rideId) async {
    currentStatus = AppConstants.statusDriverArriving;
    return _createModel(status: AppConstants.statusDriverArriving);
  }

  @override
  Future<RideModel> markArrived(String rideId) async {
    currentStatus = AppConstants.statusDriverArrived;
    return _createModel(status: AppConstants.statusDriverArrived);
  }

  @override
  Future<RideModel> startRide(String rideId) async {
    currentStatus = AppConstants.statusInProgress;
    return _createModel(status: AppConstants.statusInProgress);
  }

  @override
  Future<RideModel> completeRide(String rideId) async {
    currentStatus = AppConstants.statusCompleted;
    return _createModel(status: AppConstants.statusCompleted);
  }
}

void main() {
  group('RideRepositoryImpl lifecycle tests', () {
    late FakeRideRemoteDataSource fakeRemote;
    late RideRepositoryImpl repository;

    setUp(() {
      fakeRemote = FakeRideRemoteDataSource();
      repository = RideRepositoryImpl(fakeRemote);
    });

    test('createRide returns entity with SEARCHING status', () async {
      final ride = await repository.createRide(quoteId: 'quote_1', proposedFare: 500);

      expect(ride.rideId, 'ride_123');
      expect(ride.isSearching, isTrue);
      expect(ride.isActive, isTrue);
    });

    test('driver lifecycle state transitions: arriving -> arrived -> start -> complete', () async {
      var ride = await repository.markArriving('ride_123');
      expect(ride.isDriverArriving, isTrue);

      ride = await repository.markArrived('ride_123');
      expect(ride.isDriverArrived, isTrue);

      ride = await repository.startRide('ride_123');
      expect(ride.isInProgress, isTrue);

      ride = await repository.completeRide('ride_123');
      expect(ride.isCompleted, isTrue);
      expect(ride.isActive, isFalse);
    });

    test('cancelRide updates status to CANCELLED', () async {
      final ride = await repository.cancelRide('ride_123', reason: 'Change of plan');
      expect(ride.isCancelled, isTrue);
      expect(ride.isActive, isFalse);
    });
  });
}
