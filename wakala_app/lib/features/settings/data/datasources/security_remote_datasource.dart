import '../../../../core/network/api_client.dart';
import '../models/security_token_response_model.dart';

class SecurityRemoteDatasource {
  SecurityRemoteDatasource({
    required this._apiClient,
    required this.securityPreferencesEndpoint,
    required this.generateTokenEndpoint,
  });

  final ApiClient _apiClient;

  final String securityPreferencesEndpoint;
  final String generateTokenEndpoint;

  Future<Map<String, dynamic>> getSecurityPreferences() async {
    final response = await _apiClient.get(securityPreferencesEndpoint);

    return _asMap(response);
  }

  Future<Map<String, dynamic>> updateSecurityPreferences(
    Map<String, Object?> preferences,
  ) async {
    final response = await _apiClient.put(
      securityPreferencesEndpoint,
      data: preferences,
    );

    return _asMap(response);
  }

  Future<SecurityTokenResponseModel> generateSecurityToken({
    required String password,
  }) async {
    final response = await _apiClient.post(
      generateTokenEndpoint,
      data: {'password': password},
    );

    return SecurityTokenResponseModel.fromJson(_asMap(response));
  }

  Map<String, dynamic> _asMap(Object? response) {
    Object? payload = response;

    if (payload is Map && payload.containsKey('data')) {
      payload = payload['data'];
    }

    if (payload is! Map) {
      throw const FormatException('Invalid security response.');
    }

    return Map<String, dynamic>.from(payload);
  }
}
