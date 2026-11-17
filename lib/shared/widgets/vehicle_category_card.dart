import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class VehicleCategoryCard extends StatelessWidget {
  final String category;
  final bool isSelected;
  final VoidCallback onTap;
  final String? fareText;

  const VehicleCategoryCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
    this.fareText,
  });

  IconData _getIcon() {
    switch (category) {
      case AppConstants.categoryBike:
        return Icons.two_wheeler_rounded;
      case AppConstants.categoryRickshaw:
        return Icons.electric_rickshaw_rounded;
      case AppConstants.categoryComfort:
        return Icons.airline_seat_recline_extra_rounded;
      case AppConstants.categoryAc:
        return Icons.ac_unit_rounded;
      case AppConstants.categoryStandard:
      default:
        return Icons.directions_car_rounded;
    }
  }

  String _getTitle() {
    switch (category) {
      case AppConstants.categoryBike:
        return 'Bike';
      case AppConstants.categoryRickshaw:
        return 'Rickshaw';
      case AppConstants.categoryComfort:
        return 'Comfort';
      case AppConstants.categoryAc:
        return 'AC Car';
      case AppConstants.categoryStandard:
      default:
        return 'Standard';
    }
  }

  String _getDescription() {
    switch (category) {
      case AppConstants.categoryBike:
        return 'Fast & economical';
      case AppConstants.categoryRickshaw:
        return 'Affordable 3-seater';
      case AppConstants.categoryComfort:
        return 'Spacious & premium';
      case AppConstants.categoryAc:
        return 'Cool & comfortable';
      case AppConstants.categoryStandard:
      default:
        return 'Everyday rides';
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.sm + 2,
          vertical: AppDimensions.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryMuted : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(30),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.sm + 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withAlpha(40)
                    : AppColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIcon(),
                color: isSelected ? AppColors.primaryDark : AppColors.secondary,
                size: 26,
              ),
            ),
            const SizedBox(width: AppDimensions.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getTitle(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headingSmall.copyWith(
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    _getDescription(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            if (fareText != null) ...[
              const SizedBox(width: AppDimensions.xs),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    fareText!,
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
