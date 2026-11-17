import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/driver_offer_card.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../controllers/rider_ride_controller.dart';

class RideNegotiationPage extends GetView<RiderRideController> {
  const RideNegotiationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Searching for Drivers'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Radar searching pulse card
              Container(
                padding: const EdgeInsets.all(AppDimensions.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryMuted,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  border: Border.all(color: AppColors.primary.withAlpha(80)),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notifying nearby drivers...',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                          Obx(() {
                            final ride = controller.activeRide.value;
                            return Text(
                              'Offered: ${Formatters.formatFare(ride?.riderProposedFare ?? 0)} • ${ride?.vehicleCategory ?? ""}',
                              style: AppTextStyles.bodySmall,
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.lg),

              // Offers Header
              Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Driver Offers (${controller.incomingOffers.length})',
                      style: AppTextStyles.headingSmall,
                    ),
                    if (controller.incomingOffers.isNotEmpty)
                      Text(
                        'Tap accept to confirm',
                        style: AppTextStyles.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.sm),

              // Offers List
              Expanded(
                child: Obx(() {
                  if (controller.incomingOffers.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.radar_rounded,
                            size: 64,
                            color: AppColors.primary.withAlpha(120),
                          ),
                          const SizedBox(height: AppDimensions.md),
                          Text(
                            'Waiting for driver offers...',
                            style: AppTextStyles.headingMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.xs),
                          Text(
                            'Drivers will respond with their best fares shortly.',
                            style: AppTextStyles.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: controller.incomingOffers.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppDimensions.md),
                    itemBuilder: (context, index) {
                      final offer = controller.incomingOffers[index];
                      return DriverOfferCard(
                        offer: offer,
                        isAccepting: controller.isAcceptingOffer.value,
                        onAccept: () => controller.acceptOffer(offer),
                        onReject: () => controller.rejectOffer(offer),
                      );
                    },
                  );
                }),
              ),

              const SizedBox(height: AppDimensions.md),

              // Cancel Ride Button
              SecondaryButton(
                text: 'Cancel Ride Request',
                textColor: AppColors.error,
                borderColor: AppColors.error.withAlpha(100),
                onPressed: () {
                  Get.defaultDialog(
                    title: 'Cancel Ride',
                    middleText:
                        'Are you sure you want to cancel this ride request?',
                    textConfirm: 'Yes, Cancel',
                    textCancel: 'Keep Searching',
                    confirmTextColor: Colors.white,
                    buttonColor: AppColors.error,
                    onConfirm: () {
                      Get.back(); // Close the dialog

                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        controller.cancelActiveRide(
                          reason: 'Cancelled by rider',
                        );
                      });
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
