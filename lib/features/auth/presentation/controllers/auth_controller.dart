import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/websocket/websocket_manager.dart';
import '../../../drivers/domain/repositories/driver_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  final DriverRepository _driverRepository;
  final WebSocketManager _webSocketManager;

  AuthController({
    required this._authRepository,
    required this._userRepository,
    required this._driverRepository,
    required this._webSocketManager,
  });

  final currentUser = Rxn<UserEntity>();
  final activeRole = AppConstants.roleRider.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  bool get isAuthenticated => currentUser.value != null;
  bool get isDriverMode => activeRole.value == AppConstants.roleDriver;
  bool get isRiderMode => activeRole.value == AppConstants.roleRider;

  Future<void> checkAuthStatus() async {
    isLoading.value = true;
    try {
      if (_authRepository.isAuthenticated) {
        final user = await _authRepository.getCurrentUser();
        if (user != null) {
          currentUser.value = user;
          _setDefaultActiveRole(user.role);
          await _webSocketManager.connect();
          _navigateBasedOnRole();
          return;
        }
      }
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      debugPrint('AuthController: checkAuthStatus failed: $e');
      Get.offAllNamed(AppRoutes.login);
    } finally {
      isLoading.value = false;
    }
  }

  void _setDefaultActiveRole(String role) {
    if (role == AppConstants.roleDriver) {
      activeRole.value = AppConstants.roleDriver;
    } else {
      activeRole.value = AppConstants.roleRider;
    }
  }

  void switchActiveRole() {
    if (currentUser.value?.canSwitchRoles == true) {
      if (activeRole.value == AppConstants.roleRider) {
        activeRole.value = AppConstants.roleDriver;
        Get.offAllNamed(AppRoutes.driverDashboard);
      } else {
        activeRole.value = AppConstants.roleRider;
        Get.offAllNamed(AppRoutes.riderHome);
      }
    }
  }

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final user = await _authRepository.login(
        email: email,
        password: password,
      );
      currentUser.value = user;
      _setDefaultActiveRole(user.role);

      await _webSocketManager.connect();
      _navigateBasedOnRole();
    } catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String role,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final user = await _authRepository.register(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        role: role,
      );
      currentUser.value = user;
      _setDefaultActiveRole(user.role);

      await _webSocketManager.connect();

      // If user selected driver, navigate to driver vehicle setup
      if (role == AppConstants.roleDriver || role == AppConstants.roleBoth) {
        Get.offAllNamed(AppRoutes.driverOnboarding);
      } else {
        Get.offAllNamed(AppRoutes.riderHome);
      }
    } catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      await _authRepository.sendPasswordReset(email);
      if (Get.context != null) {
        Get.snackbar(
          'Success',
          'Password reset link sent to $email',
          backgroundColor: Colors.black87,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    String? role,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final updated = await _userRepository.updateProfile(
        fullName: fullName,
        phoneNumber: phoneNumber,
        profileImageUrl: profileImageUrl,
        role: role,
      );
      currentUser.value = updated;
      if (Get.context != null) {
        Get.snackbar(
          'Success',
          'Profile updated successfully',
          backgroundColor: Colors.black87,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      _handleError(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      _webSocketManager.disconnect();
      await _authRepository.logout();
      currentUser.value = null;
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      debugPrint('AuthController: Logout error: $e');
      Get.offAllNamed(AppRoutes.login);
    } finally {
      isLoading.value = false;
    }
  }

  void _navigateBasedOnRole() async {
    final user = currentUser.value;
    if (user == null) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    if (user.role == AppConstants.roleDriver) {
      // Check if driver profile exists
      try {
        await _driverRepository.getProfile();
        Get.offAllNamed(AppRoutes.driverDashboard);
      } catch (_) {
        Get.offAllNamed(AppRoutes.driverOnboarding);
      }
    } else {
      Get.offAllNamed(AppRoutes.riderHome);
    }
  }

  void _handleError(dynamic error) {
    if (error is ApiException) {
      errorMessage.value = error.message;
      if (Get.context != null) {
        Get.snackbar(
          'Error',
          error.message,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } else {
      final msg = error?.toString() ?? 'Operation failed';
      errorMessage.value = msg;
      if (Get.context != null) {
        Get.snackbar(
          'Error',
          msg,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }
}
