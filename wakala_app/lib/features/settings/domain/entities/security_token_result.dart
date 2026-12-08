class SecurityTokenResult {
  const SecurityTokenResult({
    required this.token,
    required this.expiresAt,
    this.createdAt,
    this.isOneTimeUse = true,
  });

  /// Sensitive token returned by the server.
  /// Never persist this value in ordinary settings storage or logs.
  final String token;

  final DateTime expiresAt;
  final DateTime? createdAt;
  final bool isOneTimeUse;

  bool get isExpired => !DateTime.now().isBefore(expiresAt);
}
