import 'package:flutter/material.dart';

enum ThemePreference { system, light, dark }

class AppThemeModel {
  final ThemePreference preference;

  const AppThemeModel({this.preference = ThemePreference.system});

  ThemeMode get themeMode {
    switch (preference) {
      case ThemePreference.system:
        return ThemeMode.system;
      case ThemePreference.light:
        return ThemeMode.light;
      case ThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  String get storageValue => preference.name;

 
  factory AppThemeModel.fromStorageValue(String? value) {
    for (final preference in ThemePreference.values) {
      if (preference.name == value) {
        return AppThemeModel(preference: preference);
      }
    }

    return const AppThemeModel();
  }


  AppThemeModel copyWith({ThemePreference? preference}) {
    return AppThemeModel(preference: preference ?? this.preference);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppThemeModel && other.preference == preference;
  }

  @override
  int get hashCode => preference.hashCode;
}
