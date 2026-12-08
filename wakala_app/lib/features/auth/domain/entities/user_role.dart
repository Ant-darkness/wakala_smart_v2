/// Represents a role assigned to an authenticated user.
///
/// The backend remains the source of truth for available role codes.
/// Unknown role codes are preserved instead of being discarded.
class UserRole {
  const UserRole._(this.code);

  factory UserRole.fromCode(String value) {
    final normalized = value.trim().toUpperCase();

    if (normalized.isEmpty) {
      throw ArgumentError.value(value, 'value', 'Role code cannot be empty.');
    }

    return UserRole._(normalized);
  }

  final String code;

  static const UserRole owner = UserRole._('OWNER');
  static const UserRole manager = UserRole._('MANAGER');
  static const UserRole agent = UserRole._('AGENT');

  bool get isOwner => code == owner.code;

  bool get isManager => code == manager.code;

  bool get isAgent => code == agent.code;

  bool hasCode(String value) => code == value.trim().toUpperCase();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UserRole && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
