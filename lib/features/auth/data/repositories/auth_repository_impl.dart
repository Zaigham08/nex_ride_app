import 'package:flutter/foundation.dart';

import '../../../../core/firebase/firebase_auth_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/profile_sync_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final FirebaseAuthService _firebaseAuthService;

  AuthRepositoryImpl(this._remoteDataSource, this._firebaseAuthService);

  @override
  bool get isAuthenticated => _firebaseAuthService.isAuthenticated;

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    await _firebaseAuthService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Retrieve synced profile from backend
    try {
      final userModel = await _remoteDataSource.getAuthMe();
      return userModel.toEntity();
    } catch (e) {
      // If profile does not exist yet on backend, sync minimal profile
      debugPrint('AuthRepositoryImpl: /auth/me failed, syncing profile: $e');
      final fbUser = _firebaseAuthService.currentUser;
      final syncRequest = ProfileSyncRequestModel(
        email: fbUser?.email ?? email,
        fullName: fbUser?.displayName ?? email.split('@').first,
        role: 'RIDER',
      );
      final synced = await _remoteDataSource.syncProfile(syncRequest);
      return synced.toEntity();
    }
  }

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String role,
  }) async {
    await _firebaseAuthService.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final syncRequest = ProfileSyncRequestModel(
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      role: role,
    );

    final userModel = await _remoteDataSource.syncProfile(syncRequest);
    return userModel.toEntity();
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _firebaseAuthService.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDataSource.logoutBackend();
    } catch (e) {
      debugPrint(
        'AuthRepositoryImpl: Backend logout failed (proceeding locally): $e',
      );
    }
    await _firebaseAuthService.signOut();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    if (!isAuthenticated) return null;
    try {
      final userModel = await _remoteDataSource.getAuthMe();
      return userModel.toEntity();
    } catch (e) {
      debugPrint('AuthRepositoryImpl: Error fetching current user: $e');
      return null;
    }
  }
}

class UserRepositoryImpl implements UserRepository {
  final AuthRemoteDataSource _remoteDataSource;

  UserRepositoryImpl(this._remoteDataSource);

  @override
  Future<UserEntity> getMyProfile() async {
    final model = await _remoteDataSource.getUsersMe();
    return model.toEntity();
  }

  @override
  Future<UserEntity> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    String? role,
  }) async {
    final model = await _remoteDataSource.updateProfile(
      UserUpdateRequestModel(
        fullName: fullName,
        phoneNumber: phoneNumber,
        profileImageUrl: profileImageUrl,
        role: role,
      ),
    );
    return model.toEntity();
  }

  @override
  Future<UserEntity> getUserById(String userId) async {
    final model = await _remoteDataSource.getUserById(userId);
    return model.toEntity();
  }
}
