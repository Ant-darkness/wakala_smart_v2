import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wakala_app/core/theme/app_theme_mode.dart';

void main() {
  group('AppThemeModel', () {
    test('defaults to system preference', () {
      const model = AppThemeModel();

      expect(model.preference, ThemePreference.system);
      expect(model.themeMode, ThemeMode.system);
      expect(model.storageValue, 'system');
    });

    test('converts light preference correctly', () {
      const model = AppThemeModel(preference: ThemePreference.light);

      expect(model.themeMode, ThemeMode.light);
      expect(model.storageValue, 'light');
    });

    test('converts dark preference correctly', () {
      const model = AppThemeModel(preference: ThemePreference.dark);

      expect(model.themeMode, ThemeMode.dark);
      expect(model.storageValue, 'dark');
    });

    test('restores valid stored values', () {
      expect(
        AppThemeModel.fromStorageValue('light').preference,
        ThemePreference.light,
      );
      expect(
        AppThemeModel.fromStorageValue('dark').preference,
        ThemePreference.dark,
      );
      expect(
        AppThemeModel.fromStorageValue('system').preference,
        ThemePreference.system,
      );
    });

    test('uses system for null or unknown stored values', () {
      expect(
        AppThemeModel.fromStorageValue(null).preference,
        ThemePreference.system,
      );
      expect(
        AppThemeModel.fromStorageValue('unknown').preference,
        ThemePreference.system,
      );
    });

    test('copyWith changes preference without mutating original', () {
      const original = AppThemeModel();

      final updated = original.copyWith(preference: ThemePreference.dark);

      expect(original.preference, ThemePreference.system);
      expect(updated.preference, ThemePreference.dark);
    });

    test('supports value equality', () {
      const first = AppThemeModel(preference: ThemePreference.light);
      const second = AppThemeModel(preference: ThemePreference.light);

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });
  });
}
