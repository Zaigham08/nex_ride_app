import '../../domain/entities/ride_entity.dart';
import '../../domain/repositories/ride_repository.dart';
import '../datasources/ride_remote_data_source.dart';

class RideRepositoryImpl implements RideRepository {
  final RideRemoteDataSource _remoteDataSource;

  RideRepositoryImpl(this._remoteDataSource);

  @override
  Future<RideEntity> createRide({
    required String quoteId,
    required int proposedFare,
  }) async {
    final model = await _remoteDataSource.createRide(
      quoteId: quoteId,
      proposedFare: proposedFare,
    );
    return model.toEntity();
  }

  @override
  Future<List<RideEntity>> getRides({
    bool asDriver = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final models = await _remoteDataSource.getRides(
      asDriver: asDriver,
      limit: limit,
      offset: offset,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<RideEntity?> getCurrentRide({bool asDriver = false}) async {
    final model = await _remoteDataSource.getCurrentRide(asDriver: asDriver);
    return model?.toEntity();
  }

  @override
  Future<RideEntity> getRideById(String rideId) async {
    final model = await _remoteDataSource.getRideById(rideId);
    return model.toEntity();
  }

  @override
  Future<RideEntity> cancelRide(String rideId, {String? reason}) async {
    final model = await _remoteDataSource.cancelRide(rideId, reason: reason);
    return model.toEntity();
  }

  @override
  Future<RideEntity> markArriving(String rideId) async {
    final model = await _remoteDataSource.markArriving(rideId);
    return model.toEntity();
  }

  @override
  Future<RideEntity> markArrived(String rideId) async {
    final model = await _remoteDataSource.markArrived(rideId);
    return model.toEntity();
  }

  @override
  Future<RideEntity> startRide(String rideId) async {
    final model = await _remoteDataSource.startRide(rideId);
    return model.toEntity();
  }

  @override
  Future<RideEntity> completeRide(String rideId) async {
    final model = await _remoteDataSource.completeRide(rideId);
    return model.toEntity();
  }
}
