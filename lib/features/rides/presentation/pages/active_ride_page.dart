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
import '../../../../shared/widgets/secondary_button.dart';
import '../controllers/rider_ride_controller.dart';

class ActiveRidePage extends GetView<RiderRideController> {
  const ActiveRidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Live Map with Route & Driver Position
          Obx(() {
            final ride = controller.activeRide.value;
            final driverPos = controller.driverLivePosition.value;

            return MapViewWidget(
              initialCenter:
                  ride?.pickup.latLng ??
                  const LatLng(
                    AppConstants.defaultLat,
                    AppConstants.defaultLon,
                  ),
              pickupLocation: ride?.pickup.latLng,
              destinationLocation: ride?.destination.latLng,
              currentLocation: controller.currentPosition.value,
              driverLocation: driverPos,
              routePoints: controller.routeEntity.value?.polylinePoints,
              onRecenter: () => controller.initCurrentLocation(
                setPickup: false,
                recenterMap: false,
              ),
            );
          }),

          // 2. Top Status Header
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
                      controller.activeRide.value?.status ??
                      AppConstants.statusDriverSelected;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RideStatusBadge(status: status),
                      const SizedBox(width: AppDimensions.sm),
                      Text(
                        _getStatusLabel(status),
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

          // 3. Bottom Ride Details Card
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildRideDetailsSheet(),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case AppConstants.statusDriverSelected:
        return 'Driver Confirmed';
      case AppConstants.statusDriverArriving:
        return 'Driver is on the way';
      case AppConstants.statusDriverArrived:
        return 'Driver arrived at pickup';
      case AppConstants.statusInProgress:
        return 'On the way to destination';
      case AppConstants.statusCompleted:
        return 'Trip completed';
      case AppConstants.statusCancelled:
        return 'Ride cancelled';
      default:
        return status;
    }
  }

  Widget _buildRideDetailsSheet() {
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
        final ride = controller.activeRide.value;
        if (ride == null) {
          return const SizedBox.shrink();
        }

        final isCompleted = ride.isCompleted;
        final isCancelled = ride.isCancelled;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Agreed Fare & Vehicle Info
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
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_car_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppDimensions.xs),
                      Text(
                        ride.vehicleCategory,
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.md),
            const Divider(height: 1),
            const SizedBox(height: AppDimensions.md),

            // Pickup & Destination info
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.pickupPin,
                  size: 20,
                ),
                const SizedBox(width: AppDimensions.sm),
                Expanded(
                  child: Text(
                    ride.pickup.address,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                  child: Text(
                    ride.destination.address,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.lg),

            // Actions
            if (isCompleted || isCancelled) ...[
              PrimaryButton(
                text: 'Back to Home',
                onPressed: () {
                  controller.resetRideSelection();
                  Get.offAllNamed(AppRoutes.riderHome);
                },
              ),
            ] else if (ride.isDriverSelected || ride.isDriverArriving) ...[
              SecondaryButton(
                text: 'Cancel Ride',
                textColor: AppColors.error,
                borderColor: AppColors.error.withAlpha(100),
                onPressed: () {
                  Get.defaultDialog(
                    title: 'Cancel Ride',
                    middleText: 'Are you sure you want to cancel this ride?',
                    textConfirm: 'Yes, Cancel',
                    textCancel: 'Keep Ride',
                    confirmTextColor: Colors.white,
                    buttonColor: AppColors.error,
                    onConfirm: () {
                      Get.back();
                      controller.cancelActiveRide(reason: 'Cancelled by rider');
                    },
                  );
                },
              ),
            ],
          ],
        );
      }),
    );
  }
}
