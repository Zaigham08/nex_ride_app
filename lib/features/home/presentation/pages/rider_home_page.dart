import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/fare_selector.dart';
import '../../../../shared/widgets/map_view_widget.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/vehicle_category_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../locations/domain/entities/location_entity.dart';
import '../../../rides/presentation/controllers/rider_ride_controller.dart';

class RiderHomePage extends GetView<RiderRideController> {
  const RiderHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      body: Stack(
        children: [
          // 1. Interactive Map View
          Obx(
            () => MapViewWidget(
              initialCenter:
                  controller.currentPosition.value ??
                  const LatLng(
                    AppConstants.defaultLat,
                    AppConstants.defaultLon,
                  ),
              currentLocation: controller.currentPosition.value,
              pickupLocation: controller.pickupLocation.value?.latLng,
              destinationLocation: controller.destinationLocation.value?.latLng,
              routePoints: controller.routeEntity.value?.polylinePoints,
              onTapLocation: controller.onMapTapped,
            ),
          ),

          // 2. Top Header Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.md,
                vertical: AppDimensions.sm,
              ),
              child: Row(
                children: [
                  // Profile & Greeting
                  Material(
                    elevation: 3,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusFull,
                    ),
                    color: Colors.white,
                    child: InkWell(
                      onTap: () => Get.toNamed(AppRoutes.profile),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusFull,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimensions.xs + 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircleAvatar(
                              radius: 18,
                              backgroundColor: AppColors.primaryMuted,
                              child: Icon(
                                Icons.person_rounded,
                                color: AppColors.primaryDark,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.sm),
                            Obx(
                              () => Text(
                                authController.currentUser.value?.fullName ??
                                    'Rider',
                                style: AppTextStyles.labelMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppDimensions.sm),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Role switch button if user has BOTH role
                  Obx(() {
                    if (authController.currentUser.value?.canSwitchRoles ==
                        true) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppDimensions.sm),
                        child: FloatingActionButton.small(
                          heroTag: 'role_switch_btn',
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                          elevation: 3,
                          onPressed: () => authController.switchActiveRole(),
                          tooltip: 'Switch to Driver Mode',
                          child: const Icon(Icons.swap_horiz_rounded),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Ride History Button
                  FloatingActionButton.small(
                    heroTag: 'history_btn',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 3,
                    onPressed: () => Get.toNamed(
                      AppRoutes.rideHistory,
                      arguments: {'as_driver': false},
                    ),
                    tooltip: 'Ride History',
                    child: const Icon(Icons.history_rounded),
                  ),
                ],
              ),
            ),
          ),

          // 3. Bottom Booking Sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBookingBottomSheet(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingBottomSheet(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.72,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.md,
          AppDimensions.md,
          AppDimensions.md,
          AppDimensions.lg,
        ),
        child: Obx(() {
          final pickup = controller.pickupLocation.value;
          final dest = controller.destinationLocation.value;
          final quote = controller.currentQuote.value;
          final route = controller.routeEntity.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.md),

              // Location Selectors
              _buildLocationSelectorTile(
                icon: Icons.my_location_rounded,
                iconColor: AppColors.pickupPin,
                title: 'Pickup Location',
                subtitle: pickup?.title ?? 'Tap to select pickup point',
                onTap: () async {
                  final result = await Get.toNamed(
                    AppRoutes.locationSearch,
                    arguments: {
                      'title': 'Select Pickup Location',
                      'biasLat': controller.currentPosition.value?.latitude,
                      'biasLon': controller.currentPosition.value?.longitude,
                    },
                  );
                  if (result is LocationEntity) {
                    controller.selectPickup(result);
                  }
                },
              ),
              const SizedBox(height: AppDimensions.sm),
              _buildLocationSelectorTile(
                icon: Icons.location_on_rounded,
                iconColor: AppColors.destinationPin,
                title: 'Where to?',
                subtitle: dest?.title ?? 'Search destination',
                onTap: () async {
                  final result = await Get.toNamed(
                    AppRoutes.locationSearch,
                    arguments: {
                      'title': 'Select Destination',
                      'biasLat':
                          pickup?.latitude ??
                          controller.currentPosition.value?.latitude,
                      'biasLon':
                          pickup?.longitude ??
                          controller.currentPosition.value?.longitude,
                    },
                  );
                  if (result is LocationEntity) {
                    controller.selectDestination(result);
                  }
                },
              ),

              // Route Distance & Duration preview
              if (route != null) ...[
                const SizedBox(height: AppDimensions.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.md,
                    vertical: AppDimensions.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.route_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppDimensions.sm),
                      Text(
                        Formatters.formatDistance(route.distanceMeters),
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.md),
                      const Icon(
                        Icons.access_time_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppDimensions.sm),
                      Text(
                        Formatters.formatDuration(route.durationSeconds),
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        tooltip: 'Reset selection',
                        onPressed: controller.resetRideSelection,
                      ),
                    ],
                  ),
                ),
              ],

              // Vehicle Categories & Fare Selector (when route is calculated)
              if (dest != null) ...[
                const SizedBox(height: AppDimensions.md),
                Text(
                  'Select Vehicle Category',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppDimensions.sm),
                SizedBox(
                  height: 80,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: AppConstants.allVehicleCategories.map((cat) {
                      final isSelected =
                          controller.selectedCategory.value == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppDimensions.sm),
                        child: SizedBox(
                          width: 200,
                          child: VehicleCategoryCard(
                            category: cat,
                            isSelected: isSelected,
                            onTap: () => controller.selectVehicleCategory(cat),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Fare Recommendation & Adjustment
                if (quote != null) ...[
                  const SizedBox(height: AppDimensions.md),
                  FareSelector(
                    currentFare: controller.proposedFare.value,
                    recommendedFare: quote.pricing.recommendedFare,
                    minFare: quote.pricing.minimumAllowedFare,
                    maxFare: quote.pricing.maximumAllowedFare,
                    step: quote.pricing.adjustmentStep,
                    currency: quote.pricing.currency,
                    onFareChanged: controller.adjustFare,
                  ),
                ] else if (controller.isLoadingQuote.value) ...[
                  const SizedBox(height: AppDimensions.md),
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppDimensions.md),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: AppDimensions.lg),
                PrimaryButton(
                  text: quote != null
                      ? 'Find Drivers (${Formatters.formatFare(controller.proposedFare.value)})'
                      : 'Calculating Fare...',
                  isEnabled: quote != null && !controller.isLoadingQuote.value,
                  isLoading: controller.isSubmittingRide.value,
                  onPressed: controller.requestRide,
                ),
              ],
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLocationSelectorTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.md,
          vertical: AppDimensions.sm + 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: AppDimensions.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppTextStyles.labelSmall),
                  Text(
                    subtitle,
                    style: AppTextStyles.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
