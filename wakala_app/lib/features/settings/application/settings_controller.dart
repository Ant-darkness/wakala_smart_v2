import 'package:flutter/foundation.dart';

import '../domain/entities/app_settings.dart';
import '../domain/entities/daily_register.dart';
import '../domain/entities/notification_preferences.dart';
import '../domain/entities/security_preferences.dart';
import '../domain/entities/security_token_result.dart';
import '../domain/entities/smart_threshold_setting.dart';
import '../domain/repositories/settings_repository.dart';

enum SettingsLoadStatus { initial, loading, loaded, saving, failure }

class SettingsController extends ChangeNotifier {
  SettingsController({required this._repository});

  final SettingsRepository _repository;

  SettingsLoadStatus _status = SettingsLoadStatus.initial;
  String? _errorMessage;

  AppSettings _appSettings = const AppSettings(values: {});
  NotificationPreferences _notificationPreferences =
      const NotificationPreferences();
  SecurityPreferences _securityPreferences = const SecurityPreferences();
  List<SmartThresholdSetting> _thresholds = [];
  DailyRegister? _dailyRegister;

  SettingsLoadStatus get status => _status;
  String? get errorMessage => _errorMessage;

  AppSettings get appSettings => _appSettings;
  NotificationPreferences get notificationPreferences =>
      _notificationPreferences;
  SecurityPreferences get securityPreferences => _securityPreferences;
  List<SmartThresholdSetting> get thresholds => List.unmodifiable(_thresholds);
  DailyRegister? get dailyRegister => _dailyRegister;

  bool get isLoading => _status == SettingsLoadStatus.loading;
  bool get isSaving => _status == SettingsLoadStatus.saving;

  Future<void> loadSettings() async {
    _status = SettingsLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        _repository.getAppSettings(),
        _repository.getNotificationPreferences(),
        _repository.getSecurityPreferences(),
        _repository.getSmartThresholds(),
      ]);

      _appSettings = results[0] as AppSettings;
      _notificationPreferences = results[1] as NotificationPreferences;
      _securityPreferences = results[2] as SecurityPreferences;
      _thresholds = results[3] as List<SmartThresholdSetting>;

      _status = SettingsLoadStatus.loaded;
    } catch (error) {
      _errorMessage = error.toString();
      _status = SettingsLoadStatus.failure;
    }

    notifyListeners();
  }

  Future<bool> updateAppSettings(Map<String, Object?> values) async {
    return _performSave(() async {
      _appSettings = await _repository.updateAppSettings(values: values);
    });
  }

  Future<bool> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    return _performSave(() async {
      _notificationPreferences = await _repository
          .updateNotificationPreferences(preferences: preferences);
    });
  }

  Future<bool> updateSecurityPreferences(
    SecurityPreferences preferences,
  ) async {
    return _performSave(() async {
      _securityPreferences = await _repository.updateSecurityPreferences(
        preferences: preferences,
      );
    });
  }

  Future<bool> updateSmartThreshold(SmartThresholdSetting setting) async {
    return _performSave(() async {
      final updated = await _repository.updateSmartThreshold(setting: setting);

      _thresholds = [
        for (final item in _thresholds)
          if (item.id != updated.id) item,
        updated,
      ];
    });
  }

  Future<void> loadDailyRegister(DateTime date) async {
    try {
      _dailyRegister = await _repository.getDailyRegister(date: date);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = error.toString();
    }

    notifyListeners();
  }

  Future<SecurityTokenResult?> generateSecurityToken({
    required String password,
  }) async {
    try {
      _errorMessage = null;
      final result = await _repository.generateSecurityToken(
        password: password,
      );
      notifyListeners();
      return result;
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> _performSave(Future<void> Function() operation) async {
    if (_status == SettingsLoadStatus.saving) return false;

    _status = SettingsLoadStatus.saving;
    _errorMessage = null;
    notifyListeners();

    try {
      await operation();
      _status = SettingsLoadStatus.loaded;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      _status = SettingsLoadStatus.failure;
      notifyListeners();
      return false;
    }
  }
}
