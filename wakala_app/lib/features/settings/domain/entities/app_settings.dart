class AppSettings {
  const AppSettings({required this.values, this.updatedAt});

  final Map<String, Object?> values;
  final DateTime? updatedAt;

  Object? getValue(String key) => values[key];

  String? getString(String key) {
    final value = values[key];
    return value is String ? value : null;
  }

  bool? getBool(String key) {
    final value = values[key];
    return value is bool ? value : null;
  }

  int? getInt(String key) {
    final value = values[key];
    return value is int ? value : null;
  }

  AppSettings copyWith({Map<String, Object?>? values, DateTime? updatedAt}) {
    return AppSettings(
      values: values ?? this.values,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
