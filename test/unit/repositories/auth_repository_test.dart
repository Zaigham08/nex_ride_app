import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/firebase/firebase_auth_service.dart';
import 'package:nex_ride_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:nex_ride_app/features/auth/data/models/profile_sync_request_model.dart';
import 'package:nex_ride_app/features/auth/data/models/user_model.dart';
import 'package:nex_ride_app/features/auth/data/repositories/auth_repository_impl.dart';

class FakeFirebaseAuthService implements FirebaseAuthService {
  bool signedIn = false;
  String? token = 'mock_firebase_id_token';

  @override
  User? get currentUser => null;

  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  bool get isAuthenticated => signedIn;

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async => token;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    signedIn = true;
    return _FakeUserCredential();
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    signedIn = true;
    return _FakeUserCredential();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<void> signOut() async {
    signedIn = false;
  }
}

class _FakeUserCredential implements UserCredential {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  UserModel? mockUser;
  bool backendLoggedOut = false;

  @override
  Future<UserModel> syncProfile(ProfileSyncRequestModel request) async {
    return mockUser ??
        UserModel(
          uid: 'user_1',
          fullName: request.fullName ?? 'Name',
          email: request.email ?? 'email@test.com',
          phoneNumber: request.phoneNumber ?? '+923001234567',
          role: request.role ?? 'RIDER',
        );
  }

  @override
  Future<UserModel> getAuthMe() async {
    if (mockUser != null) return mockUser!;
    throw Exception('User not found');
  }

  @override
  Future<void> logoutBackend() async {
    backendLoggedOut = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('AuthRepositoryImpl tests', () {
    late FakeFirebaseAuthService fakeAuth;
    late FakeAuthRemoteDataSource fakeRemote;
    late AuthRepositoryImpl repository;

    setUp(() {
      fakeAuth = FakeFirebaseAuthService();
      fakeRemote = FakeAuthRemoteDataSource();
      repository = AuthRepositoryImpl(fakeRemote, fakeAuth);
    });

    test('register calls Firebase and syncs profile with backend', () async {
      final user = await repository.register(
        email: 'rider@example.com',
        password: 'password123',
        fullName: 'New Rider',
        phoneNumber: '+923001112233',
        role: 'RIDER',
      );

      expect(user.fullName, 'New Rider');
      expect(user.email, 'rider@example.com');
      expect(fakeAuth.signedIn, isTrue);
    });

    test('login fetches profile from backend on success', () async {
      fakeRemote.mockUser = const UserModel(
        uid: 'user_existing',
        fullName: 'Existing User',
        email: 'exist@example.com',
        phoneNumber: '+923009998877',
        role: 'BOTH',
      );

      final user = await repository.login(
        email: 'exist@example.com',
        password: 'password123',
      );

      expect(user.uid, 'user_existing');
      expect(user.canSwitchRoles, isTrue);
      expect(fakeAuth.signedIn, isTrue);
    });

    test('logout calls backend logout and signs out from Firebase', () async {
      fakeAuth.signedIn = true;
      await repository.logout();

      expect(fakeRemote.backendLoggedOut, isTrue);
      expect(fakeAuth.signedIn, isFalse);
    });
  });
}
