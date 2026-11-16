import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';

class RideStatusBadge extends StatelessWidget {
  final String status;

  const RideStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case AppConstants.statusSearching:
        bg = AppColors.info.withAlpha(30);
        fg = AppColors.info;
        label = 'Searching';
        break;
      case AppConstants.statusDriverSelected:
        bg = AppColors.primary.withAlpha(30);
        fg = AppColors.primaryDark;
        label = 'Driver Selected';
        break;
      case AppConstants.statusDriverArriving:
        bg = AppColors.warning.withAlpha(30);
        fg = AppColors.warning;
        label = 'Driver Arriving';
        break;
      case AppConstants.statusDriverArrived:
        bg = AppColors.primary.withAlpha(30);
        fg = AppColors.primaryDark;
        label = 'Driver Arrived';
        break;
      case AppConstants.statusInProgress:
        bg = AppColors.primary.withAlpha(40);
        fg = AppColors.primaryDark;
        label = 'In Progress';
        break;
      case AppConstants.statusCompleted:
        bg = AppColors.success.withAlpha(30);
        fg = AppColors.success;
        label = 'Completed';
        break;
      case AppConstants.statusCancelled:
        bg = AppColors.error.withAlpha(30);
        fg = AppColors.error;
        label = 'Cancelled';
        break;
      case AppConstants.statusExpired:
        bg = AppColors.disabled.withAlpha(50);
        fg = AppColors.textSecondary;
        label = 'Expired';
        break;
      default:
        bg = AppColors.disabled.withAlpha(50);
        fg = AppColors.textSecondary;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.sm + 2,
        vertical: AppDimensions.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
