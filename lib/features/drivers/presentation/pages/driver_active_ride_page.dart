import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/map_view_widget.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/ride_status_badge.dart';
import '../controllers/driver_controller.dart';

class DriverActiveRidePage extends GetView<DriverController> {
  const DriverActiveRidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Map View
          Obx(() {
            final ride = controller.activeDriverRide.value;
            final driverPos = controller.currentPosition.value;

            return MapViewWidget(
              initialCenter:
                  ride?.pickup.latLng ??
                  const LatLng(
                    AppConstants.defaultLat,
                    AppConstants.defaultLon,
                  ),
              pickupLocation: ride?.pickup.latLng,
              destinationLocation: ride?.destination.latLng,
              currentLocation: driverPos,
              driverLocation: driverPos,
              onRecenter: controller.refreshCurrentLocation,
            );
          }),

          // 2. Top Status Badge
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.md),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.md,
                  vertical: AppDimensions.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Obx(() {
                  final status =
                      controller.activeDriverRide.value?.status ??
                      AppConstants.statusDriverSelected;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RideStatusBadge(status: status),
                      const SizedBox(width: AppDimensions.sm),
                      Text(
                        _getStatusInstruction(status),
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

          // 3. Bottom Driver Action Sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildDriverActionSheet(),
          ),
        ],
      ),
    );
  }

  String _getStatusInstruction(String status) {
    switch (status) {
      case AppConstants.statusDriverSelected:
        return 'Head towards pickup';
      case AppConstants.statusDriverArriving:
        return 'Arriving at pickup';
      case AppConstants.statusDriverArrived:
        return 'Waiting for rider to board';
      case AppConstants.statusInProgress:
        return 'Driving to destination';
      case AppConstants.statusCompleted:
        return 'Trip Completed';
      default:
        return status;
    }
  }

  Widget _buildDriverActionSheet() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.lg),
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
      child: Obx(() {
        final ride = controller.activeDriverRide.value;
        if (ride == null) {
          return const SizedBox.shrink();
        }

        final status = ride.status;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Agreed Fare & Rider Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Agreed Fare', style: AppTextStyles.labelSmall),
                    Text(
                      Formatters.formatFare(
                        ride.finalAgreedFare ?? ride.riderProposedFare,
                        currency: ride.currency,
                      ),
                      style: AppTextStyles.headingLarge.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.md,
                    vertical: AppDimensions.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Text(
                    'Cash Payment',
                    style: AppTextStyles.labelSmall.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.md),
            const Divider(height: 1),
            const SizedBox(height: AppDimensions.md),

            // Pickup & Destination
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.pickupPin,
                  size: 20,
                ),
                const SizedBox(width: AppDimensions.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pickup', style: AppTextStyles.labelSmall),
                      Text(
                        ride.pickup.address,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.sm),
            Row(
              children: [
                const Icon(
                  Icons.location_pin,
                  color: AppColors.destinationPin,
                  size: 20,
                ),
                const SizedBox(width: AppDimensions.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Destination', style: AppTextStyles.labelSmall),
                      Text(
                        ride.destination.address,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.lg),

            // Dynamic Action Button based on Ride State Machine
            _buildStateButton(status),
          ],
        );
      }),
    );
  }

  Widget _buildStateButton(String status) {
    switch (status) {
      case AppConstants.statusDriverSelected:
        return PrimaryButton(
          text: 'I am on the way (Mark Arriving)',
          isLoading: controller.isActionLoading.value,
          onPressed: controller.markArriving,
        );
      case AppConstants.statusDriverArriving:
        return PrimaryButton(
          text: 'I have arrived at pickup (Mark Arrived)',
          backgroundColor: AppColors.warning,
          isLoading: controller.isActionLoading.value,
          onPressed: controller.markArrived,
        );
      case AppConstants.statusDriverArrived:
        return PrimaryButton(
          text: 'Start Journey',
          isLoading: controller.isActionLoading.value,
          onPressed: controller.startTrip,
        );
      case AppConstants.statusInProgress:
        return PrimaryButton(
          text: 'Complete Journey (Collect Fare)',
          backgroundColor: AppColors.success,
          isLoading: controller.isActionLoading.value,
          onPressed: controller.completeTrip,
        );
      case AppConstants.statusCompleted:
      case AppConstants.statusCancelled:
        return PrimaryButton(
          text: 'Back to Dashboard',
          onPressed: () => Get.offAllNamed(AppRoutes.driverDashboard),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
