import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/operational_line.dart';

class OperationalLineModel extends OperationalLine {
  const OperationalLineModel({
    required super.id,
    required super.name,
    super.code,
    super.description,
    super.commissionRate,
    super.status,
    super.isActive,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory OperationalLineModel.fromDatabase(db.OperationalLine row) {
    return OperationalLineModel(
      id: row.id,
      name: row.name,
      code: row.code,
      description: row.description,
      commissionRate: row.commissionRate,
      status: row.status,
      isActive: row.isActive,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt * 1000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt * 1000),
      deletedAt: row.deletedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.deletedAt! * 1000),
    );
  }

  factory OperationalLineModel.fromJson(Map<String, dynamic> json) {
    final id = _readString(json, ['id']);
    final name = _readString(json, ['name']);

    if (id.isEmpty || name.isEmpty) {
      throw const FormatException('Operational line id and name are required.');
    }

    return OperationalLineModel(
      id: id,
      name: name,
      code: _readNullableString(json, ['code']),
      description: _readNullableString(json, ['description']),
      commissionRate: _readString(json, [
        'commission_rate',
        'commissionRate',
      ], fallback: '0'),
      status: _readString(json, ['status'], fallback: 'ACTIVE'),
      isActive: _readBool(json, ['is_active', 'isActive'], fallback: true),
      createdAt: _readDateTime(json, ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, ['updated_at', 'updatedAt']),
      deletedAt: _readNullableDateTime(json, ['deleted_at', 'deletedAt']),
    );
  }

  factory OperationalLineModel.fromEntity(OperationalLine entity) {
    return OperationalLineModel(
      id: entity.id,
      name: entity.name,
      code: entity.code,
      description: entity.description,
      commissionRate: entity.commissionRate,
      status: entity.status,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      deletedAt: entity.deletedAt,
    );
  }

  db.OperationalLinesCompanion toCompanion() {
    return db.OperationalLinesCompanion(
      id: Value(id),
      name: Value(name),
      code: Value(code),
      description: Value(description),
      commissionRate: Value(commissionRate),
      status: Value(status),
      isActive: Value(isActive),
      createdAt: Value(createdAt.millisecondsSinceEpoch ~/ 1000),
      updatedAt: Value(updatedAt.millisecondsSinceEpoch ~/ 1000),
      deletedAt: Value(
        deletedAt == null ? null : deletedAt!.millisecondsSinceEpoch ~/ 1000,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'description': description,
      'commission_rate': commissionRate,
      'status': status,
      'is_active': isActive,
      'created_at': createdAt.millisecondsSinceEpoch ~/ 1000,
      'updated_at': updatedAt.millisecondsSinceEpoch ~/ 1000,
      'deleted_at': deletedAt == null
          ? null
          : deletedAt!.millisecondsSinceEpoch ~/ 1000,
    };
  }

  static String _readString(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = json[key];

      if (value != null) {
        return value.toString();
      }
    }

    return fallback;
  }

  static String? _readNullableString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];

      if (value != null) {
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

        if (normalized == 'true' || normalized == '1') {
          return true;
        }

        if (normalized == 'false' || normalized == '0') {
          return false;
        }
      }
    }

    return fallback;
  }

  static DateTime _readDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is DateTime) return value;

      if (value is num) {
        final timestamp = value.toInt();
        final milliseconds = timestamp.abs() < 100000000000
            ? timestamp * 1000
            : timestamp;

        return DateTime.fromMillisecondsSinceEpoch(milliseconds);
      }

      if (value is String && value.isNotEmpty) {
        final numeric = int.tryParse(value);

        if (numeric != null) {
          final milliseconds = numeric.abs() < 100000000000
              ? numeric * 1000
              : numeric;

          return DateTime.fromMillisecondsSinceEpoch(milliseconds);
        }

        final parsed = DateTime.tryParse(value);

        if (parsed != null) return parsed;
      }
    }

    throw FormatException('Missing or invalid timestamp: ${keys.join(', ')}');
  }

  static DateTime? _readNullableDateTime(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];

      if (value == null) continue;

      if (value is DateTime) return value;

      if (value is num) {
        final timestamp = value.toInt();
        final milliseconds = timestamp.abs() < 100000000000
            ? timestamp * 1000
            : timestamp;

        return DateTime.fromMillisecondsSinceEpoch(milliseconds);
      }

      if (value is String && value.isNotEmpty) {
        final numeric = int.tryParse(value);

        if (numeric != null) {
          final milliseconds = numeric.abs() < 100000000000
              ? numeric * 1000
              : numeric;

          return DateTime.fromMillisecondsSinceEpoch(milliseconds);
        }

        return DateTime.tryParse(value);
      }
    }

    return null;
  }
}
