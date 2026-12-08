import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required this._authRepository});

  final AuthRepository _authRepository;

  @override
  Future<UserProfile?> getProfile({bool forceRefresh = false}) async {
    final AuthUser? user = await _authRepository.getCurrentUser(
      forceRefresh: forceRefresh,
    );

    if (user == null) return null;

    return UserProfile(
      id: user.id,
      fullName: user.fullName,
      phoneNumber: user.phoneNumber,
      email: user.email,
      role: user.role,
      isActive: user.isActive,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }
}
