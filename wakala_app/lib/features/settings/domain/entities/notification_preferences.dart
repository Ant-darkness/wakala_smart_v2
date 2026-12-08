class NotificationPreferences {
  const NotificationPreferences({
    this.pushEnabled = true,
    this.transactionAlerts = true,
    this.securityAlerts = true,
    this.dailyReminders = true,
    this.syncAlerts = true,
    this.quietHoursEnabled = false,
    this.quietHoursStart,
    this.quietHoursEnd,
  });

  final bool pushEnabled;
  final bool transactionAlerts;
  final bool securityAlerts;
  final bool dailyReminders;
  final bool syncAlerts;

  final bool quietHoursEnabled;
  final String? quietHoursStart;
  final String? quietHoursEnd;

  NotificationPreferences copyWith({
    bool? pushEnabled,
    bool? transactionAlerts,
    bool? securityAlerts,
    bool? dailyReminders,
    bool? syncAlerts,
    bool? quietHoursEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
  }) {
    return NotificationPreferences(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      transactionAlerts: transactionAlerts ?? this.transactionAlerts,
      securityAlerts: securityAlerts ?? this.securityAlerts,
      dailyReminders: dailyReminders ?? this.dailyReminders,
      syncAlerts: syncAlerts ?? this.syncAlerts,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
    );
  }
}
