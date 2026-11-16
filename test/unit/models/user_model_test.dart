import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/features/auth/data/models/user_model.dart';

void main() {
  group('UserModel serialization tests', () {
    test('parses complete user JSON from backend', () {
      final json = {
        'uid': 'fb_user_123',
        'full_name': 'Ahmed Khan',
        'email': 'ahmed@example.com',
        'phone_number': '+923001234567',
        'role': 'BOTH',
        'profile_image_url': 'https://example.com/avatar.png',
        'account_status': 'ACTIVE',
      };

      final model = UserModel.fromJson(json);

      expect(model.uid, 'fb_user_123');
      expect(model.fullName, 'Ahmed Khan');
      expect(model.email, 'ahmed@example.com');
      expect(model.phoneNumber, '+923001234567');
      expect(model.role, 'BOTH');
      expect(model.profileImageUrl, 'https://example.com/avatar.png');
      expect(model.accountStatus, 'ACTIVE');

      final entity = model.toEntity();
      expect(entity.canSwitchRoles, isTrue);
      expect(entity.isRider, isTrue);
      expect(entity.isDriver, isTrue);
    });

    test('serializes back to JSON correctly', () {
      const model = UserModel(
        uid: 'user_456',
        fullName: 'Tariq Driver',
        email: 'tariq@example.com',
        phoneNumber: '+923007654321',
        role: 'DRIVER',
      );

      final json = model.toJson();

      expect(json['uid'], 'user_456');
      expect(json['full_name'], 'Tariq Driver');
      expect(json['role'], 'DRIVER');
    });
  });
}
