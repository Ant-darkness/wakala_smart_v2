import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wakala_app/core/theme/app_theme_mode.dart';
import 'package:wakala_app/core/theme/theme_controller.dart';

void main() {
  group('ThemeController', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('defaults to system preference', () {
      final model = container.read(themeControllerProvider);

      expect(model.preference, ThemePreference.system);
      expect(model.themeMode, ThemeMode.system);
    });

    test('sets light mode', () {
      container.read(themeControllerProvider.notifier).setLightMode();

      expect(
        container.read(themeControllerProvider).preference,
        ThemePreference.light,
      );
    });

    test('sets dark mode', () {
      container.read(themeControllerProvider.notifier).setDarkMode();

      expect(
        container.read(themeControllerProvider).preference,
        ThemePreference.dark,
      );
    });

    test('sets system mode', () {
      final controller = container.read(themeControllerProvider.notifier);

      controller.setDarkMode();
      controller.setSystemMode();

      expect(
        container.read(themeControllerProvider).preference,
        ThemePreference.system,
      );
    });

    test('sets preference directly', () {
      final controller = container.read(themeControllerProvider.notifier);

      controller.setPreference(ThemePreference.light);

      expect(
        container.read(themeControllerProvider).themeMode,
        ThemeMode.light,
      );
    });

    test('accepts Flutter ThemeMode values', () {
      final controller = container.read(themeControllerProvider.notifier);

      controller.setThemeMode(ThemeMode.dark);
      expect(
        container.read(themeControllerProvider).preference,
        ThemePreference.dark,
      );

      controller.setThemeMode(ThemeMode.light);
      expect(
        container.read(themeControllerProvider).preference,
        ThemePreference.light,
      );

      controller.setThemeMode(ThemeMode.system);
      expect(
        container.read(themeControllerProvider).preference,
        ThemePreference.system,
      );
    });
  });
}
