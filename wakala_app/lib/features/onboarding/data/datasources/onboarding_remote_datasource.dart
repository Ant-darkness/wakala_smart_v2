import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/profile_setup_model.dart';

class OnboardingRemoteDatasource {
  OnboardingRemoteDatasource({
    required this._apiClient,
    required String profileEndpoint,
  }) : _profileEndpoint = _validateEndpoint(profileEndpoint);

  final ApiClient _apiClient;
  final String _profileEndpoint;

  Future<ProfileSetupModel?> getProfile() async {
    try {
      final response = await _apiClient.get<dynamic>(_profileEndpoint);

      final payload = _extractPayload(response.data);

      return ProfileSetupModel.fromJson(payload);
    } on NotFoundException {
      // HTTP 404 means the authenticated user has no profile yet.
      return null;
    }
  }

  Future<ProfileSetupModel> saveProfile(
    Map<String, dynamic> profileData,
  ) async {
    if (profileData.isEmpty) {
      throw ArgumentError.value(
        profileData,
        'profileData',
        'Profile data cannot be empty.',
      );
    }

    final response = await _apiClient.put<dynamic>(
      _profileEndpoint,
      data: profileData,
    );

    final payload = _extractPayload(response.data);

    return ProfileSetupModel.fromJson(payload);
  }

  Map<String, dynamic> _extractPayload(dynamic responseData) {
    if (responseData is! Map) {
      throw const FormatException(
        'Expected an object in the onboarding API response.',
      );
    }

    final root = Map<String, dynamic>.from(responseData);
    final data = root['data'];

    if (data is Map) {
      final dataMap = Map<String, dynamic>.from(data);
      final profile = dataMap['profile'];

      if (profile is Map) {
        return Map<String, dynamic>.from(profile);
      }

      return dataMap;
    }

    final profile = root['profile'];

    if (profile is Map) {
      return Map<String, dynamic>.from(profile);
    }

    return root;
  }

  static String _validateEndpoint(String endpoint) {
    final value = endpoint.trim();

    if (value.isEmpty) {
      throw ArgumentError.value(
        endpoint,
        'profileEndpoint',
        'A non-empty API endpoint is required.',
      );
    }

    if (!value.startsWith('/')) {
      throw ArgumentError.value(
        endpoint,
        'profileEndpoint',
        'The endpoint must be a relative API path starting with "/".',
      );
    }

    return value;
  }
}
