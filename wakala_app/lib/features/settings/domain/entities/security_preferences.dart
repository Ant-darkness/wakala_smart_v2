class SecurityPreferences {
  const SecurityPreferences({
    this.biometricEnabled = false,
    this.requireAuthenticationForSensitiveActions = true,
    this.autoLockMinutes = 5,
    this.loginAlertsEnabled = true,
    this.sessionTimeoutEnabled = true,
  });

  final bool biometricEnabled;
  final bool requireAuthenticationForSensitiveActions;
  final int autoLockMinutes;
  final bool loginAlertsEnabled;
  final bool sessionTimeoutEnabled;

  SecurityPreferences copyWith({
    bool? biometricEnabled,
    bool? requireAuthenticationForSensitiveActions,
    int? autoLockMinutes,
    bool? loginAlertsEnabled,
    bool? sessionTimeoutEnabled,
  }) {
    return SecurityPreferences(
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      requireAuthenticationForSensitiveActions:
          requireAuthenticationForSensitiveActions ??
          this.requireAuthenticationForSensitiveActions,
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      loginAlertsEnabled: loginAlertsEnabled ?? this.loginAlertsEnabled,
      sessionTimeoutEnabled:
          sessionTimeoutEnabled ?? this.sessionTimeoutEnabled,
    );
  }
}
