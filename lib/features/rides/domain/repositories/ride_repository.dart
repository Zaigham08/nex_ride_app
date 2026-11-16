import '../entities/ride_entity.dart';

abstract class RideRepository {
  Future<RideEntity> createRide({
    required String quoteId,
    required int proposedFare,
  });

  Future<List<RideEntity>> getRides({
    bool asDriver = false,
    int limit = 20,
    int offset = 0,
  });

  Future<RideEntity?> getCurrentRide({bool asDriver = false});

  Future<RideEntity> getRideById(String rideId);

  Future<RideEntity> cancelRide(String rideId, {String? reason});

  Future<RideEntity> markArriving(String rideId);

  Future<RideEntity> markArrived(String rideId);

  Future<RideEntity> startRide(String rideId);

  Future<RideEntity> completeRide(String rideId);
}
