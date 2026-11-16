import '../../../../core/network/dio_client.dart';
import '../models/ride_model.dart';

abstract class RideRemoteDataSource {
  Future<RideModel> createRide({
    required String quoteId,
    required int proposedFare,
  });

  Future<List<RideModel>> getRides({
    bool asDriver = false,
    int limit = 20,
    int offset = 0,
  });

  Future<RideModel?> getCurrentRide({bool asDriver = false});

  Future<RideModel> getRideById(String rideId);

  Future<RideModel> cancelRide(String rideId, {String? reason});

  Future<RideModel> markArriving(String rideId);

  Future<RideModel> markArrived(String rideId);

  Future<RideModel> startRide(String rideId);

  Future<RideModel> completeRide(String rideId);
}

class RideRemoteDataSourceImpl implements RideRemoteDataSource {
  final DioClient _dioClient;

  RideRemoteDataSourceImpl(this._dioClient);

  @override
  Future<RideModel> createRide({
    required String quoteId,
    required int proposedFare,
  }) async {
    final response = await _dioClient.post<RideModel>(
      '/rides',
      data: {
        'quote_id': quoteId,
        'proposed_fare': proposedFare,
      },
      fromJson: (json) => RideModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<List<RideModel>> getRides({
    bool asDriver = false,
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _dioClient.get<List<RideModel>>(
      '/rides',
      queryParameters: {
        'as_driver': asDriver,
        'limit': limit,
        'offset': offset,
      },
      fromJson: (json) {
        if (json is List) {
          return json
              .map((e) => RideModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (json is Map<String, dynamic> && json['rides'] is List) {
          return (json['rides'] as List)
              .map((e) => RideModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        return <RideModel>[];
      },
    );
    return response.data ?? [];
  }

  @override
  Future<RideModel?> getCurrentRide({bool asDriver = false}) async {
    try {
      final response = await _dioClient.get<RideModel?>(
        '/rides/current',
        queryParameters: {'as_driver': asDriver},
        fromJson: (json) {
          if (json == null || json is! Map<String, dynamic>) return null;
          return RideModel.fromJson(json);
        },
      );
      return response.data;
    } catch (_) {
      // 404 or null when no active ride in progress
      return null;
    }
  }

  @override
  Future<RideModel> getRideById(String rideId) async {
    final response = await _dioClient.get<RideModel>(
      '/rides/$rideId',
      fromJson: (json) => RideModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<RideModel> cancelRide(String rideId, {String? reason}) async {
    final response = await _dioClient.post<RideModel>(
      '/rides/$rideId/cancel',
      data: {
        'reason': reason ?? 'Cancelled by user',
      },
      fromJson: (json) => RideModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<RideModel> markArriving(String rideId) async {
    final response = await _dioClient.post<RideModel>(
      '/rides/$rideId/arriving',
      fromJson: (json) => RideModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<RideModel> markArrived(String rideId) async {
    final response = await _dioClient.post<RideModel>(
      '/rides/$rideId/arrived',
      fromJson: (json) => RideModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<RideModel> startRide(String rideId) async {
    final response = await _dioClient.post<RideModel>(
      '/rides/$rideId/start',
      fromJson: (json) => RideModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<RideModel> completeRide(String rideId) async {
    final response = await _dioClient.post<RideModel>(
      '/rides/$rideId/complete',
      fromJson: (json) => RideModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }
}
