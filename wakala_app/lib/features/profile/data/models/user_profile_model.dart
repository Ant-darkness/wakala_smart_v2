import '../../../auth/domain/entities/user_role.dart';
import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required super.id,
    required super.fullName,
    required super.role,
    required super.isActive,
    super.username,
    super.phoneNumber,
    super.email,
    super.lastLoginAt,
    super.createdAt,
    super.updatedAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final id = _readString(json, const ['id', 'user_id']);
    final fullName = _readString(json, const ['full_name', 'fullName', 'name']);
    final roleCode = _readString(json, const ['role', 'role_code', 'roleCode']);

    if (id.isEmpty) {
      throw const FormatException('Profile response has no user ID.');
    }

    if (roleCode.isEmpty) {
      throw const FormatException('Profile response has no role.');
    }

    return UserProfileModel(
      id: id,
      fullName: fullName,
      role: UserRole.fromCode(roleCode),
      isActive: _readBool(json, const [
        'is_active',
        'isActive',
        'active',
      ], defaultValue: true),
      username: _readNullableString(json, const ['username', 'user_name']),
      phoneNumber: _readNullableString(json, const [
        'phone_number',
        'phoneNumber',
        'phone',
      ]),
      email: _readNullableString(json, const ['email']),
      lastLoginAt: _readDateTime(json, const ['last_login_at', 'lastLoginAt']),
      createdAt: _readDateTime(json, const ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, const ['updated_at', 'updatedAt']),
    );
  }

  factory UserProfileModel.fromEntity(UserProfile profile) {
    return UserProfileModel(
      id: profile.id,
      fullName: profile.fullName,
      role: profile.role,
      isActive: profile.isActive,
      username: profile.username,
      phoneNumber: profile.phoneNumber,
      email: profile.email,
      lastLoginAt: profile.lastLoginAt,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'role': role.code,
      'is_active': isActive,
      if (username != null) 'username': username,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (email != null) 'email': email,
      if (lastLoginAt != null)
        'last_login_at': lastLoginAt!.toUtc().toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
    };
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is String) return value.trim();
      if (value is num) return value.toString();
    }

    return '';
  }

  static String? _readNullableString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];

      if (value == null) continue;

      if (value is String) return value.trim();

      return value.toString();
    }

    return null;
  }

  static bool _readBool(
    Map<String, dynamic> json,
    List<String> keys, {
    required bool defaultValue,
  }) {
    for (final key in keys) {
      final value = json[key];

      if (value is bool) return value;
      if (value is num) return value != 0;

      if (value is String) {
        switch (value.trim().toLowerCase()) {
          case 'true':
          case '1':
          case 'yes':
            return true;
          case 'false':
          case '0':
          case 'no':
            return false;
        }
      }
    }

    return defaultValue;
  }

  static DateTime? _readDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is DateTime) return value;

      if (value is String && value.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(value);

        if (parsed != null) return parsed.toLocal();
      }

      if (value is int) {
        final milliseconds = value.abs() < 100000000000 ? value * 1000 : value;

        return DateTime.fromMillisecondsSinceEpoch(
          milliseconds,
          isUtc: true,
        ).toLocal();
      }
    }

    return null;
  }
}
