import '../../domain/entities/user_profile.dart';
import '../models/user_profile_model.dart';

/// Remote data source for the authenticated user's profile.
///
/// The HTTP contract is intentionally injected because the backend
/// endpoint and response structure have not yet been confirmed.
class ProfileRemoteDatasource {
  ProfileRemoteDatasource({required this._fetchProfile});

  final Future<Map<String, dynamic>?> Function({required bool forceRefresh})
  _fetchProfile;

  Future<UserProfile?> getProfile({bool forceRefresh = false}) async {
    final response = await _fetchProfile(forceRefresh: forceRefresh);

    if (response == null) return null;

    return UserProfileModel.fromJson(response);
  }
}
