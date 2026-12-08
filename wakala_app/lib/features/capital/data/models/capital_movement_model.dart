import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/capital_movement.dart';

class CapitalMovementModel extends CapitalMovement {
  const CapitalMovementModel({
    required super.id,
    required super.movementType,
    required super.amount,
    super.currency = 'TZS',
    super.description,
    super.referenceNumber,
    super.relatedAccountId,
    super.relatedNetworkId,
    super.createdBy,
    required super.movementAt,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory CapitalMovementModel.fromDatabase(db.CapitalMovement row) {
    return CapitalMovementModel(
      id: row.id,
      movementType: row.movementType,
      amount: row.amount,
      currency: row.currency,
      description: row.description,
      referenceNumber: row.referenceNumber,
      relatedAccountId: row.relatedAccountId,
      relatedNetworkId: row.relatedNetworkId,
      createdBy: row.createdBy,
      movementAt: _fromUnix(row.movementAt),
      createdAt: _fromUnix(row.createdAt),
      updatedAt: _fromUnix(row.updatedAt),
      deletedAt: row.deletedAt == null ? null : _fromUnix(row.deletedAt!),
    );
  }

  factory CapitalMovementModel.fromEntity(CapitalMovement entity) {
    return CapitalMovementModel(
      id: entity.id,
      movementType: entity.movementType,
      amount: entity.amount,
      currency: entity.currency,
      description: entity.description,
      referenceNumber: entity.referenceNumber,
      relatedAccountId: entity.relatedAccountId,
      relatedNetworkId: entity.relatedNetworkId,
      createdBy: entity.createdBy,
      movementAt: entity.movementAt,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      deletedAt: entity.deletedAt,
    );
  }

  factory CapitalMovementModel.fromJson(Map<String, dynamic> json) {
    return CapitalMovementModel(
      id: _requiredString(json, ['id', 'movement_id']),
      movementType: _requiredString(json, [
        'movement_type',
        'movementType',
        'type',
      ]),
      amount: _requiredString(json, ['amount']),
      currency: _optionalString(json, ['currency'], fallback: 'TZS') ?? 'TZS',
      description: _optionalString(json, ['description']),
      referenceNumber: _optionalString(json, [
        'reference_number',
        'referenceNumber',
      ]),
      relatedAccountId: _optionalString(json, [
        'related_account_id',
        'relatedAccountId',
      ]),
      relatedNetworkId: _optionalString(json, [
        'related_network_id',
        'relatedNetworkId',
      ]),
      createdBy: _optionalString(json, ['created_by', 'createdBy']),
      movementAt: _readDateTime(json, ['movement_at', 'movementAt']),
      createdAt: _readDateTime(json, ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, ['updated_at', 'updatedAt']),
      deletedAt: _readNullableDateTime(json, ['deleted_at', 'deletedAt']),
    );
  }

  db.CapitalMovementsCompanion toCompanion() {
    return db.CapitalMovementsCompanion.insert(
      id: id,
      movementType: movementType,
      amount: amount,
      currency: Value(currency),
      description: Value(description),
      referenceNumber: Value(referenceNumber),
      relatedAccountId: Value(relatedAccountId),
      relatedNetworkId: Value(relatedNetworkId),
      createdBy: Value(createdBy),
      movementAt: _toUnix(movementAt),
      createdAt: _toUnix(createdAt),
      updatedAt: _toUnix(updatedAt),
      deletedAt: Value(deletedAt == null ? null : _toUnix(deletedAt!)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'movement_type': movementType,
      'amount': amount,
      'currency': currency,
      'description': description,
      'reference_number': referenceNumber,
      'related_account_id': relatedAccountId,
      'related_network_id': relatedNetworkId,
      'created_by': createdBy,
      'movement_at': movementAt.toUtc().toIso8601String(),
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  static int _toUnix(DateTime value) => value.millisecondsSinceEpoch ~/ 1000;

  static DateTime _fromUnix(int value) =>
      DateTime.fromMillisecondsSinceEpoch(value * 1000);

  static String _requiredString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    throw FormatException('Missing required field: ${keys.first}');
  }

  static String? _optionalString(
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

    return fallback;
  }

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
