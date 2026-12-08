import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/auth_user_model.dart';
import '../models/login_request_model.dart';
import '../models/register_request_model.dart';
import '../../domain/entities/auth_tokens.dart';

class AuthRemoteDatasource {
  AuthRemoteDatasource({required this._apiClient});

  final ApiClient _apiClient;

  Future<({AuthUserModel user, AuthTokens tokens})> login({
    required LoginRequestModel request,
  }) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.login,
      data: request.toJson(),
    );

    final payload = _extractPayload(response.data);

    final userJson = _readNestedMap(payload, const [
      'user',
      'account',
      'profile',
    ]);

    if (userJson == null) {
      throw const FormatException(
        'Login response does not contain a user object.',
      );
    }

    final tokenJson =
        _readNestedMap(payload, const ['tokens', 'session']) ?? payload;

    return (
      user: AuthUserModel.fromJson(userJson),
      tokens: _parseTokens(tokenJson),
    );
  }

  Future<Map<String, dynamic>> register({
    required RegisterRequestModel request,
  }) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.register,
      data: request.toJson(),
    );

    return _extractPayload(response.data);
  }

  Future<void> logout() async {
    await _apiClient.post<dynamic>(ApiEndpoints.logout);
  }

  Future<AuthTokens> refreshSession({required String refreshToken}) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.refreshToken,
      data: {'refresh_token': refreshToken},
    );

    final payload = _extractPayload(response.data);
    final tokenJson =
        _readNestedMap(payload, const ['tokens', 'session']) ?? payload;

    return _parseTokens(tokenJson);
  }

  Future<AuthUserModel> getCurrentUser() async {
    final response = await _apiClient.get<dynamic>(ApiEndpoints.currentUser);

    final payload = _extractPayload(response.data);

    final userJson =
        _readNestedMap(payload, const ['user', 'account', 'profile']) ??
        payload;

    return AuthUserModel.fromJson(userJson);
  }

  Future<Map<String, dynamic>> forgotPassword({
    required Map<String, dynamic> payload,
  }) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.forgotPassword,
      data: payload,
    );

    return _extractPayload(response.data);
  }

  Future<Map<String, dynamic>> resetPassword({
    required Map<String, dynamic> payload,
  }) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.resetPassword,
      data: payload,
    );

    return _extractPayload(response.data);
  }

  Future<Map<String, dynamic>> changePassword({
    required Map<String, dynamic> payload,
  }) async {
    final response = await _apiClient.post<dynamic>(
      ApiEndpoints.changePassword,
      data: payload,
    );

    return _extractPayload(response.data);
  }

  AuthTokens _parseTokens(Map<String, dynamic> json) {
    final accessToken = _readString(json, const [
      'access_token',
      'accessToken',
      'token',
    ]);

    if (accessToken.isEmpty) {
      throw const FormatException(
        'Authentication response has no access token.',
      );
    }

    final refreshToken = _readNullableString(json, const [
      'refresh_token',
      'refreshToken',
    ]);

    final tokenType = _readString(json, const ['token_type', 'tokenType']);

    return AuthTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      tokenType: tokenType.isEmpty ? 'Bearer' : tokenType,
      accessTokenExpiresAt: _readDateTime(json, const [
        'access_token_expires_at',
        'accessTokenExpiresAt',
        'expires_at',
        'expiresAt',
      ]),
      refreshTokenExpiresAt: _readDateTime(json, const [
        'refresh_token_expires_at',
        'refreshTokenExpiresAt',
      ]),
    );
  }

  Map<String, dynamic> _extractPayload(dynamic responseData) {
    if (responseData is! Map) {
      throw const FormatException(
        'Expected an object in the authentication response.',
      );
    }

    final root = Map<String, dynamic>.from(responseData);

    final data = root['data'];

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    return root;
  }

  Map<String, dynamic>? _readNestedMap(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];

      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
    }

    return null;
  }

  String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    return '';
  }

  String? _readNullableString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    return null;
  }

  DateTime? _readDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is String && value.trim().isNotEmpty) {
        return DateTime.tryParse(value)?.toLocal();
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
