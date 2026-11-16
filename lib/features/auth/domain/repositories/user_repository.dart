import '../../domain/entities/user_entity.dart';

abstract class UserRepository {
  Future<UserEntity> getMyProfile();
  Future<UserEntity> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    String? role,
  });
  Future<UserEntity> getUserById(String userId);
}
