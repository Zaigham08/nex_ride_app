import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

class FareSelectorShimmer extends StatelessWidget {
  const FareSelectorShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark
        ? const Color(0xFF334155)
        : const Color(0xFFE2E8F0);
    final highlightColor = isDark
        ? const Color(0xFF475569)
        : const Color(0xFFF8FAFC);
    final containerBg = isDark ? AppColors.surfaceDark : AppColors.background;
    final borderColor = isDark ? const Color(0xFF334155) : AppColors.border;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: borderColor),
      ),
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        period: const Duration(milliseconds: 1400),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _shimmerBox(
                  width: 72,
                  height: 16,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                _shimmerBox(
                  width: 140,
                  height: 22,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.md),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _shimmerCircle(size: 48),
                const SizedBox(width: AppDimensions.lg),

                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _shimmerBox(
                      width: 130,
                      height: 32,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSm,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.xs),
                    _shimmerBox(
                      width: 90,
                      height: 14,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSm,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppDimensions.lg),

                _shimmerCircle(size: 48),
              ],
            ),
            const SizedBox(height: AppDimensions.md),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _shimmerBox(
                  width: 70,
                  height: 14,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
                _shimmerBox(
                  width: 70,
                  height: 14,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    BorderRadius? borderRadius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            borderRadius ?? BorderRadius.circular(AppDimensions.radiusSm),
      ),
    );
  }

  Widget _shimmerCircle({required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}
