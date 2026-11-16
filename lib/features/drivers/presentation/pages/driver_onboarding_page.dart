import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../controllers/driver_controller.dart';

class DriverOnboardingPage extends StatefulWidget {
  const DriverOnboardingPage({super.key});

  @override
  State<DriverOnboardingPage> createState() => _DriverOnboardingPageState();
}

class _DriverOnboardingPageState extends State<DriverOnboardingPage> {
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _colorController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _selectedCategory = AppConstants.categoryStandard;

  final driverController = Get.find<DriverController>();

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    _regNumberController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() == true) {
      driverController.registerVehicle(
        make: _makeController.text.trim(),
        model: _modelController.text.trim(),
        color: _colorController.text.trim(),
        registrationNumber: _regNumberController.text.trim().toUpperCase(),
        category: _selectedCategory,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Profile Setup'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vehicle Information',
                  style: AppTextStyles.displayMedium,
                ),
                const SizedBox(height: AppDimensions.xs),
                Text(
                  'Provide your vehicle details so riders can identify your ride.',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppDimensions.lg),

                // Vehicle Category Dropdown
                Text(
                  'Vehicle Category',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppDimensions.xs + 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.md),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCategory,
                      isExpanded: true,
                      items: AppConstants.allVehicleCategories.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Text(cat, style: AppTextStyles.bodyLarge),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCategory = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.md),

                // Make
                CustomTextField(
                  controller: _makeController,
                  label: 'Vehicle Make',
                  hintText: 'e.g. Toyota, Honda, Suzuki',
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Enter vehicle make' : null,
                ),
                const SizedBox(height: AppDimensions.md),

                // Model
                CustomTextField(
                  controller: _modelController,
                  label: 'Vehicle Model',
                  hintText: 'e.g. Corolla, Civic, Alto, CG125',
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Enter vehicle model' : null,
                ),
                const SizedBox(height: AppDimensions.md),

                // Color
                CustomTextField(
                  controller: _colorController,
                  label: 'Color',
                  hintText: 'e.g. White, Black, Silver',
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Enter vehicle color' : null,
                ),
                const SizedBox(height: AppDimensions.md),

                // Registration Number
                CustomTextField(
                  controller: _regNumberController,
                  label: 'Registration Number',
                  hintText: 'e.g. LEA-1234, ICT-5678',
                  textInputAction: TextInputAction.done,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Enter registration number'
                      : null,
                ),
                const SizedBox(height: AppDimensions.xl),

                // Submit Button
                Obx(
                  () => PrimaryButton(
                    text: 'Complete Setup & Start Driving',
                    isLoading: driverController.isLoading.value,
                    onPressed: _onSubmit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
