import '../../domain/entities/app_settings.dart';

class AppSettingsModel {
  const AppSettingsModel({required this.values, this.updatedAt});

  final Map<String, Object?> values;
  final DateTime? updatedAt;

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    final rawValues = json['values'] ?? json['settings'];

    final values = rawValues is Map
        ? Map<String, Object?>.from(rawValues)
        : <String, Object?>{};

    return AppSettingsModel(
      values: values,
      updatedAt: _parseDate(json['updated_at'] ?? json['updatedAt']),
    );
  }

  factory AppSettingsModel.fromEntity(AppSettings entity) {
    return AppSettingsModel(values: entity.values, updatedAt: entity.updatedAt);
  }

  factory AppSettingsModel.empty() {
    return const AppSettingsModel(values: {});
  }

  AppSettings toEntity() {
    return AppSettings(values: values, updatedAt: updatedAt);
  }

  Map<String, dynamic> toJson() {
    return {
      'values': values,
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    return null;
  }
}
