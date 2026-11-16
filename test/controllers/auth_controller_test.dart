import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nex_ride_app/core/websocket/websocket_events.dart';
import 'package:nex_ride_app/core/websocket/websocket_manager.dart';
import 'package:nex_ride_app/features/auth/domain/entities/user_entity.dart';
import 'package:nex_ride_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:nex_ride_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nex_ride_app/features/drivers/domain/entities/driver_entity.dart';
import 'package:nex_ride_app/features/drivers/domain/repositories/driver_repository.dart';

class MockAuthRepository implements AuthRepository {
  bool authed = false;
  UserEntity? mockUser;

  @override
  bool get isAuthenticated => authed;

  @override
  Future<UserEntity?> getCurrentUser() async => mockUser;

  @override
  Future<UserEntity> login({required String email, required String password}) async {
    authed = true;
    return mockUser ??
        const UserEntity(
          uid: 'u1',
          fullName: 'Test User',
          email: 'test@example.com',
          phoneNumber: '+923001234567',
          role: 'BOTH',
        );
  }

  @override
  Future<UserEntity> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String role,
  }) async {
    authed = true;
    return UserEntity(
      uid: 'u2',
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      role: role,
    );
  }

  @override
  Future<void> logout() async {
    authed = false;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}
}

class MockUserRepository implements UserRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockDriverRepository implements DriverRepository {
  @override
  Future<DriverEntity> getProfile() async {
    return const DriverEntity(
      uid: 'd1',
      vehicle: VehicleEntity(
        make: 'Honda',
        model: 'Civic',
        color: 'Black',
        registrationNumber: 'ICT-99',
        category: 'STANDARD',
      ),
      verificationStatus: 'VERIFIED',
      availabilityStatus: 'AVAILABLE',
      rating: 5.0,
      totalRides: 10,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockWebSocketManager implements WebSocketManager {
  @override
  WsConnectionState state = WsConnectionState.disconnected;

  @override
  Stream<WsConnectionState> get stateStream => const Stream.empty();

  @override
  Stream<WsMessage> get messageStream => const Stream.empty();

  @override
  Future<void> connect() async {
    state = WsConnectionState.connected;
  }

  @override
  void disconnect() {
    state = WsConnectionState.disconnected;
  }

  @override
  void send(String event, data) {}

  @override
  void sendDriverLocation({required double latitude, required double longitude, double? heading, double? speed}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthController tests', () {
    late MockAuthRepository mockAuth;
    late MockUserRepository mockUser;
    late MockDriverRepository mockDriver;
    late MockWebSocketManager mockWs;
    late AuthController controller;

    setUp(() {
      Get.testMode = true;
      mockAuth = MockAuthRepository();
      mockUser = MockUserRepository();
      mockDriver = MockDriverRepository();
      mockWs = MockWebSocketManager();

      controller = AuthController(
        authRepository: mockAuth,
        userRepository: mockUser,
        driverRepository: mockDriver,
        webSocketManager: mockWs,
      );
    });

    test('login sets currentUser and role properly', () async {
      await controller.login('test@example.com', 'password123');

      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUser.value?.fullName, 'Test User');
      expect(mockWs.state, WsConnectionState.connected);
    });

    test('role switching works for users with BOTH role', () async {
      await controller.login('both@example.com', 'password123');

      expect(controller.isRiderMode, isTrue);
      expect(controller.currentUser.value?.canSwitchRoles, isTrue);

      controller.switchActiveRole();
      expect(controller.isDriverMode, isTrue);

      controller.switchActiveRole();
      expect(controller.isRiderMode, isTrue);
    });

    test('logout clears user state and disconnects socket', () async {
      await controller.login('test@example.com', 'password123');
      expect(controller.isAuthenticated, isTrue);

      await controller.logout();
      expect(controller.currentUser.value, isNull);
      expect(controller.isAuthenticated, isFalse);
      expect(mockWs.state, WsConnectionState.disconnected);
    });
  });
}
