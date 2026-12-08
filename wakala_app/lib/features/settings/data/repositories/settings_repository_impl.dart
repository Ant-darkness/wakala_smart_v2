import '../../domain/entities/app_settings.dart';
import '../../domain/entities/daily_register.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/entities/security_preferences.dart';
import '../../domain/entities/security_token_result.dart';
import '../../domain/entities/smart_threshold_setting.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/security_remote_datasource.dart';
import '../datasources/settings_local_datasource.dart';
import '../datasources/settings_remote_datasource.dart';
import '../models/app_settings_model.dart';
import '../models/smart_threshold_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({
    required SettingsLocalDatasource localDatasource,
    required SettingsRemoteDatasource remoteDatasource,
    required SecurityRemoteDatasource securityDatasource,
  }) : _local = localDatasource,
       _remote = remoteDatasource,
       _security = securityDatasource;

  final SettingsLocalDatasource _local;
  final SettingsRemoteDatasource _remote;
  final SecurityRemoteDatasource _security;

  @override
  Future<AppSettings> getAppSettings() async {
    try {
      final remote = await _remote.getAppSettings();
      await _local.saveAppSettings(remote.values);
      return remote.toEntity();
    } catch (_) {
      return (await _local.getAppSettings()).toEntity();
    }
  }

  @override
  Future<AppSettings> updateAppSettings({
    required Map<String, Object?> values,
  }) async {
    await _local.saveAppSettings(values);

    try {
      final remote = await _remote.updateAppSettings(values);
      await _local.saveAppSettings(remote.values);
      return remote.toEntity();
    } catch (_) {
      return AppSettingsModel(values: values).toEntity();
    }
  }

  @override
  Future<NotificationPreferences> getNotificationPreferences() async {
    final values = await _local.getNotificationPreferences();

    return _notificationFromMap(values);
  }

  @override
  Future<NotificationPreferences> updateNotificationPreferences({
    required NotificationPreferences preferences,
  }) async {
    await _local.saveNotificationPreferences(_notificationToMap(preferences));

    return preferences;
  }

  @override
  Future<SecurityPreferences> getSecurityPreferences() async {
    try {
      final values = await _security.getSecurityPreferences();
      await _local.saveSecurityPreferences(values);
      return _securityFromMap(values);
    } catch (_) {
      return _securityFromMap(await _local.getSecurityPreferences());
    }
  }

  @override
  Future<SecurityPreferences> updateSecurityPreferences({
    required SecurityPreferences preferences,
  }) async {
    final values = _securityToMap(preferences);

    await _local.saveSecurityPreferences(values);

    try {
      final remote = await _security.updateSecurityPreferences(values);
      await _local.saveSecurityPreferences(remote);
      return _securityFromMap(remote);
    } catch (_) {
      return preferences;
    }
  }

  @override
  Future<DailyRegister?> getDailyRegister({required DateTime date}) async {
    final register = await _local.getDailyRegister(date);
    return register?.toEntity();
  }

  @override
  Future<List<SmartThresholdSetting>> getSmartThresholds() async {
    try {
      final remote = await _remote.getSmartThresholds();
      await _local.saveSmartThresholds(remote);
      return remote.map((item) => item.toEntity()).toList();
    } catch (_) {
      final local = await _local.getSmartThresholds();
      return local.map((item) => item.toEntity()).toList();
    }
  }

  @override
  Future<SmartThresholdSetting> updateSmartThreshold({
    required SmartThresholdSetting setting,
  }) async {
    final model = SmartThresholdModel.fromEntity(setting);
    final current = await _local.getSmartThresholds();

    final updated = [
      for (final item in current)
        if (item.id != setting.id) item,
      model,
    ];

    await _local.saveSmartThresholds(updated);

    try {
      final remote = await _remote.updateSmartThreshold(model);
      final refreshed = await _local.getSmartThresholds();
      final replacement = [
        for (final item in refreshed)
          if (item.id != remote.id) item,
        remote,
      ];
      await _local.saveSmartThresholds(replacement);
      return remote.toEntity();
    } catch (_) {
      return setting;
    }
  }

  @override
  Future<SecurityTokenResult> generateSecurityToken({
    required String password,
  }) async {
    if (password.trim().isEmpty) {
      throw ArgumentError.value(password, 'password', 'Password is required.');
    }

    final result = await _security.generateSecurityToken(password: password);

    // Token is returned to the caller only. It is never cached locally.
    return result.toEntity();
  }

  NotificationPreferences _notificationFromMap(Map<String, Object?> values) {
    return NotificationPreferences(
      pushEnabled: _boolValue(values['push_enabled'], true),
      transactionAlerts: _boolValue(values['transaction_alerts'], true),
      securityAlerts: _boolValue(values['security_alerts'], true),
      dailyReminders: _boolValue(values['daily_reminders'], true),
      syncAlerts: _boolValue(values['sync_alerts'], true),
      quietHoursEnabled: _boolValue(values['quiet_hours_enabled'], false),
      quietHoursStart: values['quiet_hours_start']?.toString(),
      quietHoursEnd: values['quiet_hours_end']?.toString(),
    );
  }

  Map<String, Object?> _notificationToMap(NotificationPreferences value) {
    return {
      'push_enabled': value.pushEnabled,
      'transaction_alerts': value.transactionAlerts,
      'security_alerts': value.securityAlerts,
      'daily_reminders': value.dailyReminders,
      'sync_alerts': value.syncAlerts,
      'quiet_hours_enabled': value.quietHoursEnabled,
      'quiet_hours_start': value.quietHoursStart,
      'quiet_hours_end': value.quietHoursEnd,
    };
  }

  SecurityPreferences _securityFromMap(Map<String, Object?> values) {
    return SecurityPreferences(
      biometricEnabled: _boolValue(values['biometric_enabled'], false),
      requireAuthenticationForSensitiveActions: _boolValue(
        values['require_authentication_for_sensitive_actions'],
        true,
      ),
      autoLockMinutes: _intValue(values['auto_lock_minutes'], 5),
      loginAlertsEnabled: _boolValue(values['login_alerts_enabled'], true),
      sessionTimeoutEnabled: _boolValue(
        values['session_timeout_enabled'],
        true,
      ),
    );
  }

  Map<String, Object?> _securityToMap(SecurityPreferences value) {
    return {
      'biometric_enabled': value.biometricEnabled,
      'require_authentication_for_sensitive_actions':
          value.requireAuthenticationForSensitiveActions,
      'auto_lock_minutes': value.autoLockMinutes,
      'login_alerts_enabled': value.loginAlertsEnabled,
      'session_timeout_enabled': value.sessionTimeoutEnabled,
    };
  }

  bool _boolValue(Object? value, bool fallback) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return switch (value.toLowerCase()) {
        'true' || '1' || 'yes' => true,
        'false' || '0' || 'no' => false,
        _ => fallback,
      };
    }
    return fallback;
  }

  int _intValue(Object? value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
