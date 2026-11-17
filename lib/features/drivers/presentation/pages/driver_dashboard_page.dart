import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/map_view_widget.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../rides/domain/entities/ride_entity.dart';
import '../controllers/driver_controller.dart';

class DriverDashboardPage extends GetView<DriverController> {
  const DriverDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      body: Stack(
        children: [
          // 1. Map View
          Obx(
            () => MapViewWidget(
              initialCenter:
                  controller.currentPosition.value ??
                  const LatLng(
                    AppConstants.defaultLat,
                    AppConstants.defaultLon,
                  ),
              currentLocation: controller.currentPosition.value,
              driverLocation: controller.currentPosition.value,
              onRecenter: controller.refreshCurrentLocation,
            ),
          ),

          // 2. Top Bar with Online Switch & Profile
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.md,
                vertical: AppDimensions.sm,
              ),
              child: Row(
                children: [
                  // Online/Offline Pill
                  Obx(
                    () => Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusFull,
                      ),
                      color: controller.isOnline.value
                          ? AppColors.primary
                          : AppColors.secondary,
                      child: InkWell(
                        onTap: controller.toggleOnline,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusFull,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.md,
                            vertical: AppDimensions.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: controller.isOnline.value
                                      ? Colors.white
                                      : Colors.white54,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.sm),
                              Text(
                                controller.isOnline.value
                                    ? 'ONLINE'
                                    : 'OFFLINE',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Role switch button if BOTH
                  Obx(() {
                    if (authController.currentUser.value?.canSwitchRoles ==
                        true) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppDimensions.sm),
                        child: FloatingActionButton.small(
                          heroTag: 'driver_role_switch_btn',
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                          elevation: 3,
                          onPressed: () => authController.switchActiveRole(),
                          tooltip: 'Switch to Rider Mode',
                          child: const Icon(Icons.swap_horiz_rounded),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Driver Ride History
                  FloatingActionButton.small(
                    heroTag: 'driver_history_btn',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 3,
                    onPressed: () => Get.toNamed(
                      AppRoutes.rideHistory,
                      arguments: {'as_driver': true},
                    ),
                    tooltip: 'Driver Trip History',
                    child: const Icon(Icons.history_rounded),
                  ),
                  const SizedBox(width: AppDimensions.sm),

                  // Profile
                  FloatingActionButton.small(
                    heroTag: 'driver_profile_btn',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 3,
                    onPressed: () => Get.toNamed(AppRoutes.profile),
                    tooltip: 'Profile',
                    child: const Icon(Icons.person_rounded),
                  ),
                ],
              ),
            ),
          ),

          // 3. Bottom Incoming Requests Sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildRequestsSheet(context),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsSheet(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.55,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.md),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nearby Ride Requests (${controller.availableRideRequests.length})',
                    style: AppTextStyles.headingSmall,
                  ),
                  if (!controller.isOnline.value)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.disabled.withAlpha(50),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusSm,
                        ),
                      ),
                      child: Text('Offline', style: AppTextStyles.labelSmall),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),

          // Requests list or offline banner
          Expanded(
            child: Obx(() {
              if (!controller.isOnline.value) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.power_settings_new_rounded,
                          size: 56,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: AppDimensions.md),
                        Text(
                          'You are currently offline',
                          style: AppTextStyles.headingMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.xs),
                        Text(
                          'Go online to receive nearby ride requests and negotiate fares.',
                          style: AppTextStyles.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppDimensions.md),
                        PrimaryButton(
                          text: 'Go Online',
                          width: 160,
                          height: 40,
                          onPressed: controller.toggleOnline,
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (controller.availableRideRequests.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.radar_rounded,
                  title: 'Searching for requests...',
                  subtitle: 'Rider requests within your radius will appear here in real time.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppDimensions.md),
                itemCount: controller.availableRideRequests.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppDimensions.md),
                itemBuilder: (context, index) {
                  final ride = controller.availableRideRequests[index];
                  return _buildRideRequestCard(context, ride);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRideRequestCard(BuildContext context, RideEntity ride) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Category & Offered Fare
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.sm + 2,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryMuted,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Text(
                  ride.vehicleCategory,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.formatFare(
                      ride.riderProposedFare,
                      currency: ride.currency,
                    ),
                    style: AppTextStyles.headingLarge.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text('Rider proposed', style: AppTextStyles.labelSmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.sm),

          // Route info
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: AppColors.pickupPin,
                size: 18,
              ),
              const SizedBox(width: AppDimensions.xs),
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
          const SizedBox(height: AppDimensions.xs),
          Row(
            children: [
              const Icon(
                Icons.location_pin,
                color: AppColors.destinationPin,
                size: 18,
              ),
              const SizedBox(width: AppDimensions.xs),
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
          const SizedBox(height: AppDimensions.md),

          // Actions: Accept proposed fare or Counteroffer
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  text: 'Counteroffer',
                  height: 44,
                  onPressed: () => _showCounterOfferDialog(context, ride),
                ),
              ),
              const SizedBox(width: AppDimensions.md),
              Expanded(
                child: PrimaryButton(
                  text:
                      'Accept (${Formatters.formatFare(ride.riderProposedFare)})',
                  height: 44,
                  onPressed: () {
                    controller.submitOffer(ride, ride.riderProposedFare);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCounterOfferDialog(BuildContext context, RideEntity ride) {
    int counterFare = ride.riderProposedFare + 50;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(AppDimensions.lg),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppDimensions.radiusXl),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Submit Counteroffer', style: AppTextStyles.headingMedium),
                const SizedBox(height: AppDimensions.xs),
                Text(
                  'Rider proposed ${Formatters.formatFare(ride.riderProposedFare)}. What is your offer?',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppDimensions.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline_rounded,
                        size: 32,
                      ),
                      onPressed: () {
                        if (counterFare > ride.riderProposedFare) {
                          setModalState(() {
                            counterFare -= 10;
                          });
                        }
                      },
                    ),
                    const SizedBox(width: AppDimensions.md),
                    Text(
                      Formatters.formatFare(counterFare),
                      style: AppTextStyles.fareAmount.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.md),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 32,
                      ),
                      onPressed: () {
                        setModalState(() {
                          counterFare += 10;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.xl),
                PrimaryButton(
                  text: 'Send Offer of ${Formatters.formatFare(counterFare)}',
                  onPressed: () {
                    Get.back();
                    controller.submitOffer(ride, counterFare);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
