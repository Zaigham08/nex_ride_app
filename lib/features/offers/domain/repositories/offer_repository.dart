import '../entities/offer_entity.dart';

abstract class OfferRepository {
  Future<OfferEntity> submitOffer({
    required String rideId,
    required int offeredFare,
  });

  Future<List<OfferEntity>> getOffers(String rideId);

  Future<OfferEntity> acceptOffer({
    required String rideId,
    required String offerId,
  });

  Future<OfferEntity> rejectOffer({
    required String rideId,
    required String offerId,
  });

  Future<OfferEntity> withdrawOffer({
    required String rideId,
    required String offerId,
  });
}
