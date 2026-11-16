import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final authController = Get.find<AuthController>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final user = authController.currentUser.value;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _phoneController = TextEditingController(text: user?.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onSaveProfile() {
    authController.updateProfile(
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.lg),
        child: Column(
          children: [
            // User Avatar & Role
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.primaryMuted,
                    child: const Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.sm),
                  Obx(
                    () => Text(
                      authController.currentUser.value?.fullName ?? 'User',
                      style: AppTextStyles.headingLarge,
                    ),
                  ),
                  Obx(
                    () => Container(
                      margin: const EdgeInsets.only(top: AppDimensions.xs),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.md,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(30),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                      child: Text(
                        'Role: ${authController.currentUser.value?.role ?? "RIDER"}',
                        style: AppTextStyles.labelSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.xl),

            // Profile Fields
            CustomTextField(
              controller: _nameController,
              label: 'Full Name',
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            const SizedBox(height: AppDimensions.md),
            Obx(
              () => CustomTextField(
                controller: TextEditingController(
                  text: authController.currentUser.value?.email ?? '',
                ),
                label: 'Email (Read Only)',
                readOnly: true,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: AppDimensions.md),
            CustomTextField(
              controller: _phoneController,
              label: 'Phone Number',
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            const SizedBox(height: AppDimensions.lg),

            // Save Changes Button
            Obx(
              () => PrimaryButton(
                text: 'Save Changes',
                isLoading: authController.isLoading.value,
                onPressed: _onSaveProfile,
              ),
            ),
            const SizedBox(height: AppDimensions.xl),
            const Divider(height: 1),
            const SizedBox(height: AppDimensions.lg),

            // Role Switch (if BOTH)
            Obx(() {
              if (authController.currentUser.value?.canSwitchRoles == true) {
                return Column(
                  children: [
                    SecondaryButton(
                      text: authController.isDriverMode
                          ? 'Switch to Rider Mode'
                          : 'Switch to Driver Mode',
                      icon: Icons.swap_horiz_rounded,
                      onPressed: () => authController.switchActiveRole(),
                    ),
                    const SizedBox(height: AppDimensions.md),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),

            // Sign Out
            SecondaryButton(
              text: 'Log Out',
              textColor: AppColors.error,
              borderColor: AppColors.error.withAlpha(100),
              icon: Icons.logout_rounded,
              onPressed: () {
                Get.defaultDialog(
                  title: 'Sign Out',
                  middleText: 'Are you sure you want to sign out?',
                  textConfirm: 'Sign Out',
                  textCancel: 'Cancel',
                  confirmTextColor: Colors.white,
                  buttonColor: AppColors.error,
                  onConfirm: () {
                    Get.back();
                    authController.logout();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
