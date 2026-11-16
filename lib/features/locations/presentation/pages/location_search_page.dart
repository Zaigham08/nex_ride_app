import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../controllers/location_search_controller.dart';

class LocationSearchPage extends GetView<LocationSearchController> {
  const LocationSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final title = args['title'] as String? ?? 'Search Location';
    final double? biasLat = args['biasLat'] as double?;
    final double? biasLon = args['biasLon'] as double?;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Field
            Padding(
              padding: const EdgeInsets.all(AppDimensions.md),
              child: TextField(
                controller: controller.searchController,
                autofocus: true,
                onChanged: (val) => controller.onQueryChanged(
                  val,
                  biasLat: biasLat,
                  biasLon: biasLon,
                ),
                style: AppTextStyles.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Enter street, area, or landmark...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: Obx(() {
                    if (controller.isLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.all(AppDimensions.sm + 4),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                      );
                    }
                    if (controller.searchController.text.isNotEmpty) {
                      return IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: controller.clearSearch,
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ),
              ),
            ),
            const Divider(height: 1),

            // Suggestions List
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.suggestions.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  );
                }

                if (controller.errorMessage.isNotEmpty) {
                  return Center(
                    child: Text(
                      controller.errorMessage.value,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.error),
                    ),
                  );
                }

                if (controller.suggestions.isEmpty) {
                  return const EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'Search for a place',
                    subtitle:
                        'Type a place name, airport, mall or address above to see suggestions.',
                  );
                }

                return ListView.separated(
                  itemCount: controller.suggestions.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 56),
                  itemBuilder: (context, index) {
                    final item = controller.suggestions[index];
                    return ListTile(
                      leading: const CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.background,
                        child: Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        item.title,
                        style: AppTextStyles.labelLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        item.address,
                        style: AppTextStyles.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Get.back(result: item);
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
