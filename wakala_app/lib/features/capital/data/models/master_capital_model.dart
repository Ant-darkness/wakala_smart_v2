import 'package:drift/drift.dart' as drift;

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/master_capital.dart';

class MasterCapitalModel extends MasterCapital {
  const MasterCapitalModel({
    required super.id,
    required super.amount,
    super.currency = 'TZS',
    super.description,
    super.createdBy,
    super.updatedBy,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory MasterCapitalModel.fromDatabase(db.MasterCapital row) {
    return MasterCapitalModel(
      id: row.id,
      amount: row.amount,
      currency: row.currency,
      description: row.description,
      createdBy: row.createdBy,
      updatedBy: row.updatedBy,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt * 1000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt * 1000),
      deletedAt: row.deletedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.deletedAt! * 1000),
    );
  }

  factory MasterCapitalModel.fromEntity(MasterCapital entity) {
    return MasterCapitalModel(
      id: entity.id,
      amount: entity.amount,
      currency: entity.currency,
      description: entity.description,
      createdBy: entity.createdBy,
      updatedBy: entity.updatedBy,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      deletedAt: entity.deletedAt,
    );
  }

  factory MasterCapitalModel.fromJson(Map<String, dynamic> json) {
    return MasterCapitalModel(
      id: _readString(json, ['id', 'capital_id']),
      amount: _readString(json, ['amount', 'capital_amount']),
      currency: _readString(json, ['currency'], fallback: 'TZS'),
      description: _readNullableString(json, ['description']),
      createdBy: _readNullableString(json, ['created_by', 'createdBy']),
      updatedBy: _readNullableString(json, ['updated_by', 'updatedBy']),
      createdAt: _readDateTime(json, ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, ['updated_at', 'updatedAt']),
      deletedAt: _readNullableDateTime(json, ['deleted_at', 'deletedAt']),
    );
  }

  db.MasterCapitalsCompanion toCompanion() {
    return db.MasterCapitalsCompanion.insert(
      id: id,
      amount: amount,
      currency: drift.Value(currency),
      description: drift.Value(description),
      createdBy: drift.Value(createdBy),
      updatedBy: drift.Value(updatedBy),
      createdAt: createdAt.millisecondsSinceEpoch ~/ 1000,
      updatedAt: updatedAt.millisecondsSinceEpoch ~/ 1000,
      deletedAt: drift.Value(
        deletedAt == null ? null : deletedAt!.millisecondsSinceEpoch ~/ 1000,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'currency': currency,
      'description': description,
      'created_by': createdBy,
      'updated_by': updatedBy,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  static String _readString(
    Map<String, dynamic> json,
    List<String> keys, {
    String? fallback,
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    if (fallback != null) return fallback;

    throw FormatException('Missing required field: ${keys.first}');
  }

  static String? _readNullableString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return null;
  }

  static DateTime _readDateTime(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value is DateTime) return value;

      if (value is int || value is num) {
        final timestamp = (value as num).toInt();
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
      if (json[key] == null) return null;
    }

    try {
      return _readDateTime(json, keys);
    } on FormatException {
      return null;
    }
  }
}
