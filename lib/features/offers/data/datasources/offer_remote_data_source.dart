import '../../../../core/network/dio_client.dart';
import '../models/offer_model.dart';

abstract class OfferRemoteDataSource {
  Future<OfferModel> submitOffer({
    required String rideId,
    required int offeredFare,
  });

  Future<List<OfferModel>> getOffers(String rideId);

  Future<OfferModel> acceptOffer({
    required String rideId,
    required String offerId,
  });

  Future<OfferModel> rejectOffer({
    required String rideId,
    required String offerId,
  });

  Future<OfferModel> withdrawOffer({
    required String rideId,
    required String offerId,
  });
}

class OfferRemoteDataSourceImpl implements OfferRemoteDataSource {
  final DioClient _dioClient;

  OfferRemoteDataSourceImpl(this._dioClient);

  @override
  Future<OfferModel> submitOffer({
    required String rideId,
    required int offeredFare,
  }) async {
    final response = await _dioClient.post<OfferModel>(
      '/rides/$rideId/offers',
      data: {'offered_fare': offeredFare},
      fromJson: (json) => OfferModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<List<OfferModel>> getOffers(String rideId) async {
    final response = await _dioClient.get<List<OfferModel>>(
      '/rides/$rideId/offers',
      fromJson: (json) {
        if (json is List) {
          return json
              .map((e) => OfferModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (json is Map<String, dynamic> && json['offers'] is List) {
          return (json['offers'] as List)
              .map((e) => OfferModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return <OfferModel>[];
      },
    );
    return response.data ?? [];
  }

  @override
  Future<OfferModel> acceptOffer({
    required String rideId,
    required String offerId,
  }) async {
    final response = await _dioClient.post<OfferModel>(
      '/rides/$rideId/offers/$offerId/accept',
      fromJson: (json) => OfferModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<OfferModel> rejectOffer({
    required String rideId,
    required String offerId,
  }) async {
    final response = await _dioClient.post<OfferModel>(
      '/rides/$rideId/offers/$offerId/reject',
      fromJson: (json) => OfferModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<OfferModel> withdrawOffer({
    required String rideId,
    required String offerId,
  }) async {
    final response = await _dioClient.post<OfferModel>(
      '/rides/$rideId/offers/$offerId/withdraw',
      fromJson: (json) => OfferModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }
}
