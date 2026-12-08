import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wakala_app/core/constants/app_colors.dart';
import 'package:wakala_app/core/theme/app_theme.dart';
import 'package:wakala_app/core/theme/dark_theme.dart';
import 'package:wakala_app/core/theme/light_theme.dart';

void main() {
  group('AppTheme', () {
    test('exposes light theme from LightTheme', () {
      expect(AppTheme.lightTheme.brightness, Brightness.light);
      expect(
        AppTheme.lightTheme.scaffoldBackgroundColor,
        AppColors.lightBackground,
      );
      expect(AppTheme.lightTheme.colorScheme.primary, AppColors.primary);
    });

    test('exposes dark theme from DarkTheme', () {
      expect(AppTheme.darkTheme.brightness, Brightness.dark);
      expect(
        AppTheme.darkTheme.scaffoldBackgroundColor,
        AppColors.darkBackground,
      );
      expect(AppTheme.darkTheme.colorScheme.primary, AppColors.primary);
    });

    test('uses Material 3 in both themes', () {
      expect(AppTheme.lightTheme.useMaterial3, isTrue);
      expect(AppTheme.darkTheme.useMaterial3, isTrue);
    });

    test('both themes configure input decoration', () {
      expect(AppTheme.lightTheme.inputDecorationTheme.filled, isTrue);
      expect(AppTheme.darkTheme.inputDecorationTheme.filled, isTrue);
    });

    test('LightTheme and DarkTheme provide independent themes', () {
      expect(LightTheme.data.brightness, Brightness.light);
      expect(DarkTheme.data.brightness, Brightness.dark);
    });
  });
}
