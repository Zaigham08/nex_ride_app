import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';

class FareSelector extends StatelessWidget {
  final int currentFare;
  final int recommendedFare;
  final int minFare;
  final int maxFare;
  final int step;
  final String currency;
  final ValueChanged<int> onFareChanged;

  const FareSelector({
    super.key,
    required this.currentFare,
    required this.recommendedFare,
    required this.minFare,
    required this.maxFare,
    required this.step,
    this.currency = 'PKR',
    required this.onFareChanged,
  });

  bool get canDecrement => currentFare - step >= minFare;
  bool get canIncrement => currentFare + step <= maxFare;

  void _decrement() {
    if (canDecrement) {
      onFareChanged(currentFare - step);
    }
  }

  void _increment() {
    if (canIncrement) {
      onFareChanged(currentFare + step);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Offer',
                style: AppTextStyles.labelMedium,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryMuted,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                child: Text(
                  'Recommended: ${Formatters.formatFare(recommendedFare, currency: currency)}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Decrement button
              Material(
                color: canDecrement ? Colors.white : AppColors.disabled.withAlpha(50),
                shape: const CircleBorder(),
                elevation: canDecrement ? 2 : 0,
                child: InkWell(
                  onTap: canDecrement ? _decrement : null,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.remove_rounded,
                      color: canDecrement
                          ? AppColors.textPrimary
                          : AppColors.disabled,
                      size: 26,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.lg),
              // Current fare display
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Formatters.formatFare(currentFare, currency: currency),
                    style: AppTextStyles.fareAmount.copyWith(
                      color: currentFare < recommendedFare
                          ? AppColors.warning
                          : (currentFare > recommendedFare
                              ? AppColors.info
                              : AppColors.primaryDark),
                    ),
                  ),
                  if (currentFare == recommendedFare)
                    Text(
                      'Standard rate',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  else if (currentFare < recommendedFare)
                    Text(
                      '${Formatters.formatFare(recommendedFare - currentFare, currency: currency)} below recommended',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  else
                    Text(
                      '${Formatters.formatFare(currentFare - recommendedFare, currency: currency)} higher (Faster pickup)',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppDimensions.lg),
              // Increment button
              Material(
                color: canIncrement ? Colors.white : AppColors.disabled.withAlpha(50),
                shape: const CircleBorder(),
                elevation: canIncrement ? 2 : 0,
                child: InkWell(
                  onTap: canIncrement ? _increment : null,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.add_rounded,
                      color: canIncrement
                          ? AppColors.primary
                          : AppColors.disabled,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.md),
          // Min / Max indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Min: ${Formatters.formatFare(minFare, currency: currency)}',
                style: AppTextStyles.bodySmall,
              ),
              Text(
                'Max: ${Formatters.formatFare(maxFare, currency: currency)}',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
