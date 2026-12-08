import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/lipa_fee_rule.dart';

class LipaFeeRuleModel extends LipaFeeRule {
  const LipaFeeRuleModel({
    required super.id,
    required super.ruleKey,
    required super.ruleName,
    required super.configuration,
    super.serviceCode,
    super.isActive = true,
    super.effectiveFrom,
    super.effectiveUntil,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory LipaFeeRuleModel.fromDatabase(db.LipaFeeRule row) {
    return LipaFeeRuleModel(
      id: row.id,
      ruleKey: row.ruleKey,
      ruleName: row.ruleName,
      configuration: row.configuration,
      serviceCode: row.serviceCode,
      isActive: row.isActive,
      effectiveFrom: row.effectiveFrom == null
          ? null
          : _fromUnix(row.effectiveFrom!),
      effectiveUntil: row.effectiveUntil == null
          ? null
          : _fromUnix(row.effectiveUntil!),
      createdAt: _fromUnix(row.createdAt),
      updatedAt: _fromUnix(row.updatedAt),
      deletedAt: row.deletedAt == null ? null : _fromUnix(row.deletedAt!),
    );
  }

  factory LipaFeeRuleModel.fromEntity(LipaFeeRule entity) {
    return LipaFeeRuleModel(
      id: entity.id,
      ruleKey: entity.ruleKey,
      ruleName: entity.ruleName,
      configuration: entity.configuration,
      serviceCode: entity.serviceCode,
      isActive: entity.isActive,
      effectiveFrom: entity.effectiveFrom,
      effectiveUntil: entity.effectiveUntil,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      deletedAt: entity.deletedAt,
    );
  }

  factory LipaFeeRuleModel.fromJson(Map<String, dynamic> json) {
    return LipaFeeRuleModel(
      id: _requiredString(json, ['id', 'rule_id']),
      ruleKey: _requiredString(json, ['rule_key', 'ruleKey']),
      ruleName: _requiredString(json, ['rule_name', 'ruleName', 'name']),
      configuration: _requiredConfiguration(json),
      serviceCode: _optionalString(json, ['service_code', 'serviceCode']),
      isActive: _readBool(json, ['is_active', 'isActive'], fallback: true),
      effectiveFrom: _readNullableDateTime(json, [
        'effective_from',
        'effectiveFrom',
      ]),
      effectiveUntil: _readNullableDateTime(json, [
        'effective_until',
        'effectiveUntil',
      ]),
      createdAt: _readDateTime(json, ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, ['updated_at', 'updatedAt']),
      deletedAt: _readNullableDateTime(json, ['deleted_at', 'deletedAt']),
    );
  }

  db.LipaFeeRulesCompanion toCompanion() {
    return db.LipaFeeRulesCompanion.insert(
      id: id,
      ruleKey: ruleKey,
      ruleName: ruleName,
      configuration: configuration,
      serviceCode: Value(serviceCode),
      isActive: Value(isActive),
      effectiveFrom: Value(
        effectiveFrom == null ? null : _toUnix(effectiveFrom!),
      ),
      effectiveUntil: Value(
        effectiveUntil == null ? null : _toUnix(effectiveUntil!),
      ),
      createdAt: _toUnix(createdAt),
      updatedAt: _toUnix(updatedAt),
      deletedAt: Value(deletedAt == null ? null : _toUnix(deletedAt!)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rule_key': ruleKey,
      'rule_name': ruleName,
      'configuration': configuration,
      'service_code': serviceCode,
      'is_active': isActive,
      'effective_from': effectiveFrom?.toUtc().toIso8601String(),
      'effective_until': effectiveUntil?.toUtc().toIso8601String(),
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  static String _requiredConfiguration(Map<String, dynamic> json) {
    final value = json['configuration'];
    if (value == null) {
      throw const FormatException('Missing required field: configuration');
    }

    if (value is String) return value;

    // Supports a JSON object or array received from the backend.
    return value.toString();
  }

  static String _requiredString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    throw FormatException('Missing required field: ${keys.first}');
  }

  static String? _optionalString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return null;
  }

  static bool _readBool(
    Map<String, dynamic> json,
    List<String> keys, {
    required bool fallback,
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) {
        final normalized = value.toLowerCase().trim();
        if (normalized == 'true' || normalized == '1') return true;
        if (normalized == 'false' || normalized == '0') return false;
      }
    }

    return fallback;
  }

  static int _toUnix(DateTime value) => value.millisecondsSinceEpoch ~/ 1000;

  static DateTime _fromUnix(int value) =>
      DateTime.fromMillisecondsSinceEpoch(value * 1000);

  static DateTime _readDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is DateTime) return value;

      if (value is num) {
        final timestamp = value.toInt();
        return DateTime.fromMillisecondsSinceEpoch(
          timestamp.abs() < 100000000000 ? timestamp * 1000 : timestamp,
        );
      }

      if (value is String && value.trim().isNotEmpty) {
        final parsed = DateTime.tryParse(value);
        if (parsed != null) return parsed;

        final timestamp = int.tryParse(value);
        if (timestamp != null) {
          return DateTime.fromMillisecondsSinceEpoch(
            timestamp.abs() < 100000000000 ? timestamp * 1000 : timestamp,
          );
        }
      }
    }

    throw FormatException('Missing or invalid date field: ${keys.first}');
  }

  static DateTime? _readNullableDateTime(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      if (!json.containsKey(key)) continue;
      final value = json[key];
      if (value == null) return null;
      return _readDateTime(json, [key]);
    }

    return null;
  }
}
