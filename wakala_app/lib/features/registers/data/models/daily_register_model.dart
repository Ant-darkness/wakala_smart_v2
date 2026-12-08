import 'package:drift/drift.dart' as drift;

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/daily_register.dart' as domain;

class DailyRegisterModel extends domain.DailyRegister {
  const DailyRegisterModel({
    required super.id,
    required super.registerDate,
    required super.openingBalance,
    super.closingBalance,
    super.expectedBalance,
    super.actualBalance,
    super.variance,
    required super.status,
    super.openedBy,
    super.closedBy,
    required super.openedAt,
    super.closedAt,
    super.notes,
    required super.createdAt,
    required super.updatedAt,
    required super.syncStatus,
    required super.syncVersion,
  });

  factory DailyRegisterModel.fromDatabase(db.DailyRegister row) {
    return DailyRegisterModel(
      id: row.id,
      registerDate: row.registerDate,
      openingBalance: row.openingBalance,
      closingBalance: row.closingBalance,
      expectedBalance: row.expectedBalance,
      actualBalance: row.actualBalance,
      variance: row.variance,
      status: row.status,
      openedBy: row.openedBy,
      closedBy: row.closedBy,
      openedAt: _fromUnixSeconds(row.openedAt),
      closedAt: _nullableDateTime(row.closedAt),
      notes: row.notes,
      createdAt: _fromUnixSeconds(row.createdAt),
      updatedAt: _fromUnixSeconds(row.updatedAt),
      syncStatus: row.syncStatus,
      syncVersion: row.syncVersion,
    );
  }

  factory DailyRegisterModel.fromEntity(domain.DailyRegister register) {
    return DailyRegisterModel(
      id: register.id,
      registerDate: register.registerDate,
      openingBalance: register.openingBalance,
      closingBalance: register.closingBalance,
      expectedBalance: register.expectedBalance,
      actualBalance: register.actualBalance,
      variance: register.variance,
      status: register.status,
      openedBy: register.openedBy,
      closedBy: register.closedBy,
      openedAt: register.openedAt,
      closedAt: register.closedAt,
      notes: register.notes,
      createdAt: register.createdAt,
      updatedAt: register.updatedAt,
      syncStatus: register.syncStatus,
      syncVersion: register.syncVersion,
    );
  }

  db.DailyRegistersCompanion toCompanion() {
    return db.DailyRegistersCompanion.insert(
      id: id,
      registerDate: registerDate,
      openingBalance: drift.Value(openingBalance),
      closingBalance: drift.Value(closingBalance),
      expectedBalance: drift.Value(expectedBalance),
      actualBalance: drift.Value(actualBalance),
      variance: drift.Value(variance),
      status: drift.Value(status),
      openedBy: drift.Value(openedBy),
      closedBy: drift.Value(closedBy),
      openedAt: _toUnixSeconds(openedAt),
      closedAt: drift.Value(_nullableUnixSeconds(closedAt)),
      notes: drift.Value(notes),
      createdAt: _toUnixSeconds(createdAt),
      updatedAt: _toUnixSeconds(updatedAt),
      syncStatus: drift.Value(syncStatus),
      syncVersion: drift.Value(syncVersion),
    );
  }

  db.DailyRegistersCompanion toUpdateCompanion() {
    return db.DailyRegistersCompanion(
      id: drift.Value(id),
      registerDate: drift.Value(registerDate),
      openingBalance: drift.Value(openingBalance),
      closingBalance: drift.Value(closingBalance),
      expectedBalance: drift.Value(expectedBalance),
      actualBalance: drift.Value(actualBalance),
      variance: drift.Value(variance),
      status: drift.Value(status),
      openedBy: drift.Value(openedBy),
      closedBy: drift.Value(closedBy),
      openedAt: drift.Value(_toUnixSeconds(openedAt)),
      closedAt: drift.Value(_nullableUnixSeconds(closedAt)),
      notes: drift.Value(notes),
      createdAt: drift.Value(_toUnixSeconds(createdAt)),
      updatedAt: drift.Value(_toUnixSeconds(updatedAt)),
      syncStatus: drift.Value(syncStatus),
      syncVersion: drift.Value(syncVersion),
    );
  }

  static DateTime _fromUnixSeconds(int value) {
    return DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true);
  }

  static DateTime? _nullableDateTime(int? value) {
    if (value == null) return null;
    return _fromUnixSeconds(value);
  }

  static int _toUnixSeconds(DateTime value) {
    return value.toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  static int? _nullableUnixSeconds(DateTime? value) {
    if (value == null) return null;
    return _toUnixSeconds(value);
  }
}
