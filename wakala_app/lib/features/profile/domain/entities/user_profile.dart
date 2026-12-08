import '../../../auth/domain/entities/user_role.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.role,
    required this.isActive,
    this.username,
    this.phoneNumber,
    this.email,
    this.lastLoginAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String fullName;
  final UserRole role;
  final bool isActive;

  final String? username;
  final String? phoneNumber;
  final String? email;

  final DateTime? lastLoginAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasPhoneNumber =>
      phoneNumber != null && phoneNumber!.trim().isNotEmpty;

  bool get hasEmail => email != null && email!.trim().isNotEmpty;

  bool get hasUsername => username != null && username!.trim().isNotEmpty;

  UserProfile copyWith({
    String? id,
    String? fullName,
    UserRole? role,
    bool? isActive,
    String? username,
    String? phoneNumber,
    String? email,
    DateTime? lastLoginAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      username: username ?? this.username,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserProfile('
        'id: $id, '
        'fullName: $fullName, '
        'role: $role, '
        'isActive: $isActive'
        ')';
  }
}
