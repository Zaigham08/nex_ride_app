class UserEntity {
  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String role; // RIDER, DRIVER, BOTH
  final String? profileImageUrl;
  final String accountStatus; // ACTIVE, SUSPENDED, PENDING

  const UserEntity({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    this.profileImageUrl,
    this.accountStatus = 'ACTIVE',
  });

  bool get isRider => role == 'RIDER' || role == 'BOTH';
  bool get isDriver => role == 'DRIVER' || role == 'BOTH';
  bool get canSwitchRoles => role == 'BOTH';

  UserEntity copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? role,
    String? profileImageUrl,
    String? accountStatus,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      accountStatus: accountStatus ?? this.accountStatus,
    );
  }
}
