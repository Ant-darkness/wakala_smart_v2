import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme_mode.dart';

final themeControllerProvider =
    NotifierProvider<ThemeController, AppThemeModel>(ThemeController.new);

class ThemeController extends Notifier<AppThemeModel> {
  @override
  AppThemeModel build() {
    return const AppThemeModel();
  }

  void setPreference(ThemePreference preference) {
    state = state.copyWith(preference: preference);
  }

  void setLightMode() {
    setPreference(ThemePreference.light);
  }

  void setDarkMode() {
    setPreference(ThemePreference.dark);
  }

  void setSystemMode() {
    setPreference(ThemePreference.system);
  }

  
  void setThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        setSystemMode();
        break;
      case ThemeMode.light:
        setLightMode();
        break;
      case ThemeMode.dark:
        setDarkMode();
        break;
    }
  }

}
