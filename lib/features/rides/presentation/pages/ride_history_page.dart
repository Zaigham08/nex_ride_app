import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/ride_status_badge.dart';
import '../controllers/ride_history_controller.dart';

class RideHistoryPage extends GetView<RideHistoryController> {
  const RideHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(controller.asDriver ? 'Driver Trip History' : 'Ride History'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          );
        }

        if (controller.errorMessage.isNotEmpty && controller.rides.isEmpty) {
          return Center(
            child: Text(
              controller.errorMessage.value,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
            ),
          );
        }

        if (controller.rides.isEmpty) {
          return const EmptyStateView(
            icon: Icons.history_rounded,
            title: 'No Rides Yet',
            subtitle: 'Completed and past rides will appear here.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchRides(refresh: true),
          color: AppColors.primary,
          child: ListView.separated(
            padding: const EdgeInsets.all(AppDimensions.md),
            itemCount: controller.rides.length +
                (controller.hasMore.value ? 1 : 0),
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppDimensions.md),
            itemBuilder: (context, index) {
              if (index == controller.rides.length) {
                controller.fetchRides();
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppDimensions.md),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                );
              }

              final ride = controller.rides[index];
              final fare = ride.finalAgreedFare ?? ride.riderProposedFare;

              return InkWell(
                onTap: () => Get.toNamed(
                  AppRoutes.rideDetails,
                  arguments: {'ride': ride},
                ),
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.md),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Date & Status Badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Formatters.formatDateTime(ride.createdAt),
                            style: AppTextStyles.bodySmall,
                          ),
                          RideStatusBadge(status: ride.status),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.sm),

                      // Pickup
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: AppColors.pickupPin, size: 18),
                          const SizedBox(width: AppDimensions.xs),
                          Expanded(
                            child: Text(
                              ride.pickup.address,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.xs),

                      // Destination
                      Row(
                        children: [
                          const Icon(Icons.location_pin,
                              color: AppColors.destinationPin, size: 18),
                          const SizedBox(width: AppDimensions.xs),
                          Expanded(
                            child: Text(
                              ride.destination.address,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.md),
                      const Divider(height: 1),
                      const SizedBox(height: AppDimensions.sm),

                      // Fare & Vehicle Category
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            ride.vehicleCategory,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            Formatters.formatFare(fare, currency: ride.currency),
                            style: AppTextStyles.labelLarge.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
