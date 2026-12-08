import '../entities/user_profile.dart';

abstract interface class ProfileRepository {
  /// Gets the currently authenticated user's profile.
  Future<UserProfile?> getProfile({bool forceRefresh = false});
}
