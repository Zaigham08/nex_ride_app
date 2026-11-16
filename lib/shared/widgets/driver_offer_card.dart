import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../features/offers/domain/entities/offer_entity.dart';
import 'primary_button.dart';

class DriverOfferCard extends StatelessWidget {
  final OfferEntity offer;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final bool isAccepting;

  const DriverOfferCard({
    super.key,
    required this.offer,
    required this.onAccept,
    required this.onReject,
    this.isAccepting = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primaryMuted,
                child: Text(
                  offer.driverName.isNotEmpty
                      ? offer.driverName[0].toUpperCase()
                      : 'D',
                  style: AppTextStyles.headingMedium.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.driverName,
                      style: AppTextStyles.headingSmall,
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: AppColors.warning,
                          size: 18,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          offer.driverRating.toStringAsFixed(1),
                          style: AppTextStyles.labelSmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.sm),
                        Text(
                          '•  ${offer.vehicleDetails.category}',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Offered Fare
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.formatFare(offer.offeredFare, currency: offer.currency),
                    style: AppTextStyles.headingLarge.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Offered Fare',
                    style: AppTextStyles.labelSmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.sm + 4),
          // Vehicle Details
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.sm + 4,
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
                const SizedBox(width: AppDimensions.sm),
                Expanded(
                  child: Text(
                    offer.vehicleDetails.displayName,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.md),
          // Action Buttons
          Row(
            children: [
              // Reject button
              IconButton(
                onPressed: isAccepting ? null : onReject,
                icon: const Icon(Icons.close_rounded, color: AppColors.error),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.error.withAlpha(25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                ),
                tooltip: 'Decline Offer',
              ),
              const SizedBox(width: AppDimensions.sm),
              // Accept button
              Expanded(
                child: PrimaryButton(
                  text: 'Accept Driver',
                  onPressed: onAccept,
                  isLoading: isAccepting,
                  height: 44,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
