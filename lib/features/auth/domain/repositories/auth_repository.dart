import '../entities/user_entity.dart';
export 'user_repository.dart';

abstract class AuthRepository {
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  Future<UserEntity> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String role,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> logout();

  Future<UserEntity?> getCurrentUser();

  bool get isAuthenticated;
}
