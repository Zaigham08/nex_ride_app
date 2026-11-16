import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../domain/entities/ride_entity.dart';
import '../../domain/repositories/ride_repository.dart';

class RideHistoryController extends GetxController {
  final RideRepository _rideRepository;

  RideHistoryController({required this._rideRepository});

  final rides = <RideEntity>[].obs;
  final isLoading = false.obs;
  final isMoreLoading = false.obs;
  final hasMore = true.obs;
  final errorMessage = ''.obs;

  bool asDriver = false;
  int _offset = 0;
  static const int _limit = 20;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['as_driver'] == true) {
      asDriver = true;
    }
    fetchRides();
  }

  Future<void> fetchRides({bool refresh = false}) async {
    if (refresh) {
      _offset = 0;
      hasMore.value = true;
      isLoading.value = true;
    } else {
      if (rides.isEmpty) {
        isLoading.value = true;
      } else {
        isMoreLoading.value = true;
      }
    }

    errorMessage.value = '';

    try {
      final fetched = await _rideRepository.getRides(
        asDriver: asDriver,
        limit: _limit,
        offset: _offset,
      );

      if (refresh || _offset == 0) {
        rides.assignAll(fetched);
      } else {
        rides.addAll(fetched);
      }

      if (fetched.length < _limit) {
        hasMore.value = false;
      } else {
        _offset += fetched.length;
      }
    } catch (e) {
      errorMessage.value = 'Failed to load ride history.';
      debugPrint('RideHistoryController: Error fetching rides: $e');
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }
}
