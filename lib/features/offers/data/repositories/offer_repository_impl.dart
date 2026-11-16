import '../../domain/entities/offer_entity.dart';
import '../../domain/repositories/offer_repository.dart';
import '../datasources/offer_remote_data_source.dart';

class OfferRepositoryImpl implements OfferRepository {
  final OfferRemoteDataSource _remoteDataSource;

  OfferRepositoryImpl(this._remoteDataSource);

  @override
  Future<OfferEntity> submitOffer({
    required String rideId,
    required int offeredFare,
  }) async {
    final model = await _remoteDataSource.submitOffer(
      rideId: rideId,
      offeredFare: offeredFare,
    );
    return model.toEntity();
  }

  @override
  Future<List<OfferEntity>> getOffers(String rideId) async {
    final models = await _remoteDataSource.getOffers(rideId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<OfferEntity> acceptOffer({
    required String rideId,
    required String offerId,
  }) async {
    final model = await _remoteDataSource.acceptOffer(
      rideId: rideId,
      offerId: offerId,
    );
    return model.toEntity();
  }

  @override
  Future<OfferEntity> rejectOffer({
    required String rideId,
    required String offerId,
  }) async {
    final model = await _remoteDataSource.rejectOffer(
      rideId: rideId,
      offerId: offerId,
    );
    return model.toEntity();
  }

  @override
  Future<OfferEntity> withdrawOffer({
    required String rideId,
    required String offerId,
  }) async {
    final model = await _remoteDataSource.withdrawOffer(
      rideId: rideId,
      offerId: offerId,
    );
    return model.toEntity();
  }
}
