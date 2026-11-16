class ProfileSyncRequestModel {
  final String? fullName;
  final String? email;
  final String? phoneNumber;
  final String? role;
  final String? profileImageUrl;

  const ProfileSyncRequestModel({
    this.fullName,
    this.email,
    this.phoneNumber,
    this.role,
    this.profileImageUrl,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (fullName != null) map['full_name'] = fullName;
    if (email != null) map['email'] = email;
    if (phoneNumber != null) map['phone_number'] = phoneNumber;
    if (role != null) map['role'] = role;
    if (profileImageUrl != null) map['profile_image_url'] = profileImageUrl;
    return map;
  }
}

class UserUpdateRequestModel {
  final String? fullName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final String? role;

  const UserUpdateRequestModel({
    this.fullName,
    this.phoneNumber,
    this.profileImageUrl,
    this.role,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (fullName != null) map['full_name'] = fullName;
    if (phoneNumber != null) map['phone_number'] = phoneNumber;
    if (profileImageUrl != null) map['profile_image_url'] = profileImageUrl;
    if (role != null) map['role'] = role;
    return map;
  }
}
