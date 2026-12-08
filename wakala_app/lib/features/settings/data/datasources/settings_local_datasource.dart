import 'dart:convert';

import '../../../../core/database/daos/daily_registers_dao.dart';
import '../../../../core/database/daos/settings_dao.dart';
import '../../domain/entities/daily_register.dart';
import '../models/app_settings_model.dart';
import '../models/daily_register_model.dart';
import '../models/smart_threshold_model.dart';

class SettingsLocalDatasource {
  SettingsLocalDatasource({
    required this._settingsDao,
    required this._dailyRegistersDao,
  });

  final SettingsDao _settingsDao;
  final DailyRegistersDao _dailyRegistersDao;

  static const String _notificationPreferencesKey = 'notification_preferences';

  static const String _securityPreferencesKey = 'security_preferences';

  static const String _smartThresholdsKey = 'smart_thresholds';

  Future<AppSettingsModel> getAppSettings() async {
    final records = await _settingsDao.getAll();

    final values = <String, Object?>{};

    for (final record in records) {
      if (record.settingKey.startsWith('app.')) {
        final key = record.settingKey.substring(4);
        values[key] = _decodeValue(record.settingValue);
      }
    }

    final latestUpdatedAt = records.isEmpty
        ? null
        : records
              .map((record) => record.updatedAt)
              .reduce((a, b) => a > b ? a : b);

    return AppSettingsModel(
      values: values,
      updatedAt: latestUpdatedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(latestUpdatedAt, isUtc: true),
    );
  }

  Future<void> saveAppSettings(Map<String, Object?> values) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    for (final entry in values.entries) {
      await _settingsDao.setValue(
        key: 'app.${entry.key}',
        value: jsonEncode(entry.value),
        updatedAt: now,
      );
    }
  }

  Future<Map<String, Object?>> getStoredPreferences(String key) async {
    final record = await _settingsDao.getByKey(key);

    if (record == null) return {};

    final decoded = _decodeValue(record.settingValue);

    if (decoded is Map) {
      return Map<String, Object?>.from(decoded);
    }

    return {};
  }

  Future<void> savePreferences({
    required String key,
    required Map<String, Object?> values,
  }) async {
    await _settingsDao.setValue(
      key: key,
      value: jsonEncode(values),
      updatedAt: DateTime.now().toUtc().millisecondsSinceEpoch,
    );
  }

  Future<Map<String, Object?>> getNotificationPreferences() {
    return getStoredPreferences(_notificationPreferencesKey);
  }

  Future<void> saveNotificationPreferences(Map<String, Object?> values) {
    return savePreferences(key: _notificationPreferencesKey, values: values);
  }

  Future<Map<String, Object?>> getSecurityPreferences() {
    return getStoredPreferences(_securityPreferencesKey);
  }

  Future<void> saveSecurityPreferences(Map<String, Object?> values) {
    return savePreferences(key: _securityPreferencesKey, values: values);
  }

  Future<List<SmartThresholdModel>> getSmartThresholds() async {
    final record = await _settingsDao.getByKey(_smartThresholdsKey);

    if (record == null) return [];

    final decoded = _decodeValue(record.settingValue);

    if (decoded is! List) return [];

    return decoded
        .whereType<Map>()
        .map(
          (item) =>
              SmartThresholdModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
  }

  Future<void> saveSmartThresholds(List<SmartThresholdModel> thresholds) async {
    await _settingsDao.setValue(
      key: _smartThresholdsKey,
      value: jsonEncode(thresholds.map((item) => item.toJson()).toList()),
      updatedAt: DateTime.now().toUtc().millisecondsSinceEpoch,
    );
  }

  Future<DailyRegisterModel?> getDailyRegister(DateTime date) async {
    final dateKey = _dateKey(date);
    final register = await _dailyRegistersDao.getByDate(dateKey);

    if (register == null) return null;

    return DailyRegisterModel(
      id: register.id,
      registerDate: DateTime.parse(register.registerDate),
      status: register.status.toUpperCase() == 'CLOSED'
          ? DailyRegisterStatus.closed
          : DailyRegisterStatus.open,
      openedAt: DateTime.fromMillisecondsSinceEpoch(
        register.openedAt,
        isUtc: true,
      ),
      closedAt: register.closedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              register.closedAt!,
              isUtc: true,
            ),
      openingBalance: register.openingBalance,
      closingBalance: register.closingBalance,
      notes: register.notes,
    );
  }

  Object? _decodeValue(String value) {
    try {
      return jsonDecode(value);
    } on FormatException {
      return value;
    }
  }

  String _dateKey(DateTime date) {
    final local = date.toLocal();

    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}
