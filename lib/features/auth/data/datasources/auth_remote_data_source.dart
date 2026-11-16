import '../../../../core/network/dio_client.dart';
import '../models/profile_sync_request_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> syncProfile(ProfileSyncRequestModel request);
  Future<UserModel> getAuthMe();
  Future<void> logoutBackend();
  Future<UserModel> getUsersMe();
  Future<UserModel> updateProfile(UserUpdateRequestModel request);
  Future<UserModel> getUserById(String userId);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSourceImpl(this._dioClient);

  @override
  Future<UserModel> syncProfile(ProfileSyncRequestModel request) async {
    final response = await _dioClient.post<UserModel>(
      '/auth/profile',
      data: request.toJson(),
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<UserModel> getAuthMe() async {
    final response = await _dioClient.get<UserModel>(
      '/auth/me',
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<void> logoutBackend() async {
    await _dioClient.post<dynamic>('/auth/logout');
  }

  @override
  Future<UserModel> getUsersMe() async {
    final response = await _dioClient.get<UserModel>(
      '/users/me',
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<UserModel> updateProfile(UserUpdateRequestModel request) async {
    final response = await _dioClient.patch<UserModel>(
      '/users/me',
      data: request.toJson(),
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }

  @override
  Future<UserModel> getUserById(String userId) async {
    final response = await _dioClient.get<UserModel>(
      '/users/$userId',
      fromJson: (json) => UserModel.fromJson(json as Map<String, dynamic>),
    );
    return response.data!;
  }
}
