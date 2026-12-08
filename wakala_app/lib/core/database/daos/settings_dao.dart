import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [AppSettings])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<int> create(AppSettingsCompanion setting) {
    return into(appSettings).insert(setting);
  }

  Future<AppSetting?> getById(String id) {
    return (select(
      appSettings,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<AppSetting?> getByKey(String key) {
    return (select(
      appSettings,
    )..where((t) => t.settingKey.equals(key))).getSingleOrNull();
  }

  Future<List<AppSetting>> getAll() {
    return (select(
      appSettings,
    )..orderBy([(t) => OrderingTerm.asc(t.settingKey)])).get();
  }

  Stream<List<AppSetting>> watchAll() {
    return (select(
      appSettings,
    )..orderBy([(t) => OrderingTerm.asc(t.settingKey)])).watch();
  }

  Future<int> setValue({
    required String key,
    required String value,
    required int updatedAt,
    String? description,
  }) async {
    final existing = await getByKey(key);

    if (existing == null) {
      return into(appSettings).insert(
        AppSettingsCompanion.insert(
          id: key,
          settingKey: key,
          settingValue: value,
          description: Value(description),
          updatedAt: updatedAt,
        ),
      );
    }

    return (update(appSettings)..where((t) => t.settingKey.equals(key))).write(
      AppSettingsCompanion(
        settingValue: Value(value),
        description: description == null
            ? const Value.absent()
            : Value(description),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> deleteByKey(String key) {
    return (delete(appSettings)..where((t) => t.settingKey.equals(key))).go();
  }
}
