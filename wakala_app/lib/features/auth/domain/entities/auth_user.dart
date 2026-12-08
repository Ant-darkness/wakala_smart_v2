import 'user_role.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    this.email,
    this.isActive = true,
    this.isPhoneVerified = false,
    this.isEmailVerified = false,
    this.isTotpEnabled = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final UserRole role;

  final bool isActive;
  final bool isPhoneVerified;
  final bool isEmailVerified;
  final bool isTotpEnabled;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasVerifiedContact => isPhoneVerified || isEmailVerified;

  AuthUser copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    UserRole? role,
    bool? isActive,
    bool? isPhoneVerified,
    bool? isEmailVerified,
    bool? isTotpEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isTotpEnabled: isTotpEnabled ?? this.isTotpEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'AuthUser('
        'id: $id, '
        'fullName: $fullName, '
        'phoneNumber: $phoneNumber, '
        'role: $role, '
        'isActive: $isActive'
        ')';
  }
}
