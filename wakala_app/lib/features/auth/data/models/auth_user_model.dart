import '../../domain/entities/auth_user.dart';
import '../../domain/entities/user_role.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.fullName,
    required super.phoneNumber,
    required super.role,
    super.email,
    super.isActive,
    super.isPhoneVerified,
    super.isEmailVerified,
    super.isTotpEnabled,
    super.createdAt,
    super.updatedAt,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    final id = _readString(json, const ['id', 'user_id']);
    final fullName = _readString(json, const ['full_name', 'fullName', 'name']);
    final phoneNumber = _readString(json, const [
      'phone_number',
      'phoneNumber',
      'phone',
    ]);
    final roleCode = _readString(json, const ['role', 'role_code', 'roleCode']);

    if (id.isEmpty) {
      throw const FormatException('Auth user response has no user ID.');
    }

    if (roleCode.isEmpty) {
      throw const FormatException('Auth user response has no role.');
    }

    return AuthUserModel(
      id: id,
      fullName: fullName,
      phoneNumber: phoneNumber,
      email: _readNullableString(json, const ['email']),
      role: UserRole.fromCode(roleCode),
      isActive: _readBool(json, const [
        'is_active',
        'isActive',
        'active',
      ], defaultValue: true),
      isPhoneVerified: _readBool(json, const [
        'is_phone_verified',
        'isPhoneVerified',
        'phone_verified',
      ]),
      isEmailVerified: _readBool(json, const [
        'is_email_verified',
        'isEmailVerified',
        'email_verified',
      ]),
      isTotpEnabled: _readBool(json, const [
        'is_totp_enabled',
        'isTotpEnabled',
        'totp_enabled',
      ]),
      createdAt: _readDateTime(json, const ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, const ['updated_at', 'updatedAt']),
    );
  }

  factory AuthUserModel.fromEntity(AuthUser user) {
    return AuthUserModel(
      id: user.id,
      fullName: user.fullName,
      phoneNumber: user.phoneNumber,
      email: user.email,
      role: user.role,
      isActive: user.isActive,
      isPhoneVerified: user.isPhoneVerified,
      isEmailVerified: user.isEmailVerified,
      isTotpEnabled: user.isTotpEnabled,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone_number': phoneNumber,
      if (email != null) 'email': email,
      'role': role.code,
      'is_active': isActive,
      'is_phone_verified': isPhoneVerified,
      'is_email_verified': isEmailVerified,
      'is_totp_enabled': isTotpEnabled,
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
    bool defaultValue = false,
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
        return DateTime.tryParse(value)?.toLocal();
      }

      if (value is int) {
        // Supports Unix timestamps in seconds or milliseconds.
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
