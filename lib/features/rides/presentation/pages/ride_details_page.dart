import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/map_view_widget.dart';
import '../../../../shared/widgets/ride_status_badge.dart';
import '../../domain/entities/ride_entity.dart';

class RideDetailsPage extends StatelessWidget {
  const RideDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final ride = args['ride'] as RideEntity?;

    if (ride == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ride Details')),
        body: const Center(child: Text('Ride details not found')),
      );
    }

    final fare = ride.finalAgreedFare ?? ride.riderProposedFare;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ride Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Map Preview
            SizedBox(
              height: 220,
              child: MapViewWidget(
                initialCenter: ride.pickup.latLng,
                pickupLocation: ride.pickup.latLng,
                destinationLocation: ride.destination.latLng,
                showRecenterButton: false,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status & Fare Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RideStatusBadge(status: ride.status),
                      Text(
                        Formatters.formatFare(fare, currency: ride.currency),
                        style: AppTextStyles.displayMedium.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.xs),
                  Text(
                    Formatters.formatDateTime(ride.createdAt),
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppDimensions.lg),
                  const Divider(height: 1),
                  const SizedBox(height: AppDimensions.md),

                  // Route Addresses
                  Text('Route Details', style: AppTextStyles.headingSmall),
                  const SizedBox(height: AppDimensions.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_rounded,
                          color: AppColors.pickupPin, size: 22),
                      const SizedBox(width: AppDimensions.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pickup', style: AppTextStyles.labelSmall),
                            Text(ride.pickup.address,
                                style: AppTextStyles.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_pin,
                          color: AppColors.destinationPin, size: 22),
                      const SizedBox(width: AppDimensions.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Destination', style: AppTextStyles.labelSmall),
                            Text(ride.destination.address,
                                style: AppTextStyles.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.lg),
                  const Divider(height: 1),
                  const SizedBox(height: AppDimensions.md),

                  // Ride Info Grid
                  Text('Trip Information', style: AppTextStyles.headingSmall),
                  const SizedBox(height: AppDimensions.sm),
                  _buildInfoRow('Vehicle Category', ride.vehicleCategory),
                  if (ride.distanceMeters > 0)
                    _buildInfoRow('Distance',
                        Formatters.formatDistance(ride.distanceMeters)),
                  if (ride.durationSeconds > 0)
                    _buildInfoRow('Estimated Duration',
                        Formatters.formatDuration(ride.durationSeconds)),
                  _buildInfoRow('Recommended Fare',
                      Formatters.formatFare(ride.recommendedFare)),
                  _buildInfoRow('Rider Proposed Fare',
                      Formatters.formatFare(ride.riderProposedFare)),
                  if (ride.finalAgreedFare != null)
                    _buildInfoRow('Agreed Fare',
                        Formatters.formatFare(ride.finalAgreedFare!)),
                  if (ride.cancellationReason != null)
                    _buildInfoRow(
                        'Cancellation Reason', ride.cancellationReason!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(
            value,
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
