import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';

class LocationSearchController extends GetxController {
  final LocationRepository _locationRepository;

  LocationSearchController({required this._locationRepository});

  final searchController = TextEditingController();
  final suggestions = <LocationEntity>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  Timer? _debounceTimer;

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  void onQueryChanged(String query, {double? biasLat, double? biasLon}) {
    _debounceTimer?.cancel();

    if (query.trim().isEmpty) {
      suggestions.clear();
      isLoading.value = false;
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      _fetchSuggestions(query.trim(), biasLat: biasLat, biasLon: biasLon);
    });
  }

  Future<void> _fetchSuggestions(
    String query, {
    double? biasLat,
    double? biasLon,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final results = await _locationRepository.autocomplete(
        text: query,
        biasLat: biasLat,
        biasLon: biasLon,
        limit: 6,
      );
      suggestions.assignAll(results);
    } catch (e) {
      errorMessage.value = 'Failed to load location suggestions.';
      debugPrint('LocationSearchController: Suggestion error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clearSearch() {
    searchController.clear();
    suggestions.clear();
  }
}
