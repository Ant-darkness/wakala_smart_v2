import '../../domain/entities/security_token_result.dart';

class SecurityTokenResponseModel {
  const SecurityTokenResponseModel({
    required this.token,
    required this.expiresAt,
    this.createdAt,
    this.isOneTimeUse = true,
  });

  final String token;
  final DateTime expiresAt;
  final DateTime? createdAt;
  final bool isOneTimeUse;

  factory SecurityTokenResponseModel.fromJson(Map<String, dynamic> json) {
    final token = json['token'] ?? json['security_token'];

    if (token is! String || token.trim().isEmpty) {
      throw const FormatException(
        'Security token is missing from server response.',
      );
    }

    final expiresAt = _parseDate(json['expires_at'] ?? json['expiresAt']);

    if (expiresAt == null) {
      throw const FormatException(
        'Security token expiry is missing or invalid.',
      );
    }

    return SecurityTokenResponseModel(
      token: token,
      expiresAt: expiresAt,
      createdAt: _parseDate(json['created_at'] ?? json['createdAt']),
      isOneTimeUse:
          json['one_time_use'] as bool? ??
          json['isOneTimeUse'] as bool? ??
          true,
    );
  }

  SecurityTokenResult toEntity() {
    return SecurityTokenResult(
      token: token,
      expiresAt: expiresAt,
      createdAt: createdAt,
      isOneTimeUse: isOneTimeUse,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    return null;
  }
}
