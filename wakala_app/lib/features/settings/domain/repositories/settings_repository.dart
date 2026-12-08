import '../entities/app_settings.dart';
import '../entities/daily_register.dart';
import '../entities/notification_preferences.dart';
import '../entities/security_preferences.dart';
import '../entities/security_token_result.dart';
import '../entities/smart_threshold_setting.dart';

abstract interface class SettingsRepository {
  Future<AppSettings> getAppSettings();

  Future<AppSettings> updateAppSettings({required Map<String, Object?> values});

  Future<NotificationPreferences> getNotificationPreferences();

  Future<NotificationPreferences> updateNotificationPreferences({
    required NotificationPreferences preferences,
  });

  Future<SecurityPreferences> getSecurityPreferences();

  Future<SecurityPreferences> updateSecurityPreferences({
    required SecurityPreferences preferences,
  });

  Future<DailyRegister?> getDailyRegister({required DateTime date});

  Future<List<SmartThresholdSetting>> getSmartThresholds();

  Future<SmartThresholdSetting> updateSmartThreshold({
    required SmartThresholdSetting setting,
  });

  Future<SecurityTokenResult> generateSecurityToken({required String password});
}
