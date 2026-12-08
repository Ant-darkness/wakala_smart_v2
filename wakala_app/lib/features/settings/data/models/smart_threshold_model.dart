import '../../domain/entities/smart_threshold_setting.dart';

class SmartThresholdModel {
  const SmartThresholdModel({
    required this.id,
    required this.name,
    required this.amount,
    this.enabled = true,
    this.description,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String amount;
  final bool enabled;
  final String? description;
  final DateTime? updatedAt;

  factory SmartThresholdModel.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'] ?? json['threshold'];

    return SmartThresholdModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['key'] ?? '').toString(),
      amount: rawAmount?.toString() ?? '0',
      enabled: _parseBool(json['enabled'], defaultValue: true),
      description: json['description']?.toString(),
      updatedAt: _parseDate(json['updated_at'] ?? json['updatedAt']),
    );
  }

  factory SmartThresholdModel.fromEntity(SmartThresholdSetting entity) {
    return SmartThresholdModel(
      id: entity.id,
      name: entity.name,
      amount: entity.amount,
      enabled: entity.enabled,
      description: entity.description,
      updatedAt: entity.updatedAt,
    );
  }

  SmartThresholdSetting toEntity() {
    return SmartThresholdSetting(
      id: id,
      name: name,
      amount: amount,
      enabled: enabled,
      description: description,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'enabled': enabled,
      if (description != null) 'description': description,
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  static bool _parseBool(Object? value, {required bool defaultValue}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return switch (value.toLowerCase()) {
        'true' || '1' || 'yes' => true,
        'false' || '0' || 'no' => false,
        _ => defaultValue,
      };
    }
    return defaultValue;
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
