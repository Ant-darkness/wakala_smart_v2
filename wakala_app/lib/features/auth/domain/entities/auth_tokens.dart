class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    this.refreshToken,
    this.tokenType = 'Bearer',
    this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
  });

  final String accessToken;
  final String? refreshToken;
  final String tokenType;
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;

  bool get hasAccessToken => accessToken.trim().isNotEmpty;

  bool get hasRefreshToken =>
      refreshToken != null && refreshToken!.trim().isNotEmpty;

  bool isAccessTokenExpired({
    Duration clockSkew = const Duration(seconds: 30),
    DateTime? now,
  }) {
    final expiry = accessTokenExpiresAt;

    if (expiry == null) return false;

    return !expiry.isAfter((now ?? DateTime.now()).add(clockSkew));
  }

  bool isRefreshTokenExpired({
    Duration clockSkew = const Duration(seconds: 30),
    DateTime? now,
  }) {
    final expiry = refreshTokenExpiresAt;

    if (expiry == null) return false;

    return !expiry.isAfter((now ?? DateTime.now()).add(clockSkew));
  }

  @override
  String toString() {
    return 'AuthTokens('
        'tokenType: $tokenType, '
        'hasAccessToken: $hasAccessToken, '
        'hasRefreshToken: $hasRefreshToken'
        ')';
  }
}
