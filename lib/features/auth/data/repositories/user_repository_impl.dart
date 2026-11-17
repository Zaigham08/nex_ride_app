import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/profile_sync_request_model.dart';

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
