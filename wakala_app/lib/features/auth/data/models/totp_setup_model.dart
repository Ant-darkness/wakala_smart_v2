class TotpSetupModel {
  const TotpSetupModel({
    required this.secret,
    required this.otpauthUrl,
    this.issuer,
    this.accountName,
    this.recoveryCodes = const [],
    this.expiresAt,
  });

  /// Secret used by the authenticator application.
  ///
  /// Never print this value to logs or analytics.
  final String secret;

  /// Provisioning URI used to create the authenticator QR code.
  final String otpauthUrl;

  final String? issuer;
  final String? accountName;

  /// Recovery codes should be shown once and handled securely.
  final List<String> recoveryCodes;

  final DateTime? expiresAt;

  factory TotpSetupModel.fromJson(Map<String, dynamic> json) {
    final secret = _readString(json, const [
      'secret',
      'totp_secret',
      'totpSecret',
    ]);

    final otpauthUrl = _readString(json, const [
      'otpauth_url',
      'otpauthUrl',
      'provisioning_uri',
    ]);

    if (secret.isEmpty) {
      throw const FormatException('TOTP response has no secret.');
    }

    if (otpauthUrl.isEmpty) {
      throw const FormatException('TOTP response has no provisioning URI.');
    }

    return TotpSetupModel(
      secret: secret,
      otpauthUrl: otpauthUrl,
      issuer: _readNullableString(json, const ['issuer']),
      accountName: _readNullableString(json, const [
        'account_name',
        'accountName',
      ]),
      recoveryCodes: _readStringList(json, const [
        'recovery_codes',
        'recoveryCodes',
      ]),
      expiresAt: _readDateTime(json, const ['expires_at', 'expiresAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'secret': secret,
      'otpauth_url': otpauthUrl,
      if (issuer != null) 'issuer': issuer,
      if (accountName != null) 'account_name': accountName,
      if (recoveryCodes.isNotEmpty) 'recovery_codes': recoveryCodes,
      if (expiresAt != null) 'expires_at': expiresAt!.toUtc().toIso8601String(),
    };
  }

  static String _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String) return value.trim();
    }
    return '';
  }

  static String? _readNullableString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;
      return value.toString().trim();
    }
    return null;
  }

  static List<String> _readStringList(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];

      if (value is List) {
        return value
            .whereType<String>()
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
      }
    }

    return const [];
  }

  static DateTime? _readDateTime(Map<String, dynamic> json, List<String> keys) {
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
