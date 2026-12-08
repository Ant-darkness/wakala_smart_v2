import 'package:drift/drift.dart' as drift;

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/transaction.dart' as domain;

class TransactionModel extends domain.Transaction {
  const TransactionModel({
    required super.id,
    required super.accountId,
    required super.transactionType,
    required super.category,
    required super.amount,
    super.currency = 'TZS',
    super.description,
    super.referenceNumber,
    super.counterpartyName,
    super.counterpartyPhone,
    required super.transactionAt,
    super.status = 'COMPLETED',
    super.createdBy,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
  });

  factory TransactionModel.fromDatabase(db.Transaction row) {
    return TransactionModel(
      id: row.id,
      accountId: row.accountId,
      transactionType: row.transactionType,
      category: row.category,
      amount: row.amount,
      currency: row.currency,
      description: row.description,
      referenceNumber: row.referenceNumber,
      counterpartyName: row.counterpartyName,
      counterpartyPhone: row.counterpartyPhone,
      transactionAt: _fromUnixSeconds(row.transactionAt),
      status: row.status,
      createdBy: row.createdBy,
      createdAt: _fromUnixSeconds(row.createdAt),
      updatedAt: _fromUnixSeconds(row.updatedAt),
      deletedAt: row.deletedAt == null
          ? null
          : _fromUnixSeconds(row.deletedAt!),
    );
  }

  factory TransactionModel.fromEntity(domain.Transaction entity) {
    return TransactionModel(
      id: entity.id,
      accountId: entity.accountId,
      transactionType: entity.transactionType,
      category: entity.category,
      amount: entity.amount,
      currency: entity.currency,
      description: entity.description,
      referenceNumber: entity.referenceNumber,
      counterpartyName: entity.counterpartyName,
      counterpartyPhone: entity.counterpartyPhone,
      transactionAt: entity.transactionAt,
      status: entity.status,
      createdBy: entity.createdBy,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      deletedAt: entity.deletedAt,
    );
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: _readString(json, ['id', 'transaction_id']),
      accountId: _readString(json, ['account_id', 'accountId']),
      transactionType: _readString(json, [
        'transaction_type',
        'transactionType',
        'type',
      ]),
      category: _readString(json, ['category']),
      amount: _readString(json, ['amount']),
      currency: _readString(json, ['currency'], fallback: 'TZS'),
      description: _readNullableString(json, ['description']),
      referenceNumber: _readNullableString(json, [
        'reference_number',
        'referenceNumber',
      ]),
      counterpartyName: _readNullableString(json, [
        'counterparty_name',
        'counterpartyName',
      ]),
      counterpartyPhone: _readNullableString(json, [
        'counterparty_phone',
        'counterpartyPhone',
      ]),
      transactionAt: _readDateTime(json, ['transaction_at', 'transactionAt']),
      status: _readString(json, ['status'], fallback: 'COMPLETED'),
      createdBy: _readNullableString(json, ['created_by', 'createdBy']),
      createdAt: _readDateTime(json, ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, ['updated_at', 'updatedAt']),
      deletedAt: _readNullableDateTime(json, ['deleted_at', 'deletedAt']),
    );
  }

  db.TransactionsCompanion toCompanion() {
    return db.TransactionsCompanion.insert(
      id: id,
      accountId: accountId,
      transactionType: drift.Value(transactionType),
      category: category,
      amount: amount,
      currency: drift.Value(currency),
      description: drift.Value(description),
      referenceNumber: drift.Value(referenceNumber),
      counterpartyName: drift.Value(counterpartyName),
      counterpartyPhone: drift.Value(counterpartyPhone),
      transactionAt: transactionAt.millisecondsSinceEpoch ~/ 1000,
      status: drift.Value(status),
      createdBy: drift.Value(createdBy),
      createdAt: createdAt.millisecondsSinceEpoch ~/ 1000,
      updatedAt: updatedAt.millisecondsSinceEpoch ~/ 1000,
      deletedAt: drift.Value(
        deletedAt == null ? null : deletedAt!.millisecondsSinceEpoch ~/ 1000,
      ),
    );
  }

  db.TransactionsCompanion toUpdateCompanion() {
    return db.TransactionsCompanion(
      id: drift.Value(id),
      accountId: drift.Value(accountId),
      transactionType: drift.Value(transactionType),
      category: drift.Value(category),
      amount: drift.Value(amount),
      currency: drift.Value(currency),
      description: drift.Value(description),
      referenceNumber: drift.Value(referenceNumber),
      counterpartyName: drift.Value(counterpartyName),
      counterpartyPhone: drift.Value(counterpartyPhone),
      transactionAt: drift.Value(transactionAt.millisecondsSinceEpoch ~/ 1000),
      status: drift.Value(status),
      createdBy: drift.Value(createdBy),
      createdAt: drift.Value(createdAt.millisecondsSinceEpoch ~/ 1000),
      updatedAt: drift.Value(updatedAt.millisecondsSinceEpoch ~/ 1000),
      deletedAt: drift.Value(
        deletedAt == null ? null : deletedAt!.millisecondsSinceEpoch ~/ 1000,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'account_id': accountId,
      'transaction_type': transactionType,
      'category': category,
      'amount': amount,
      'currency': currency,
      'description': description,
      'reference_number': referenceNumber,
      'counterparty_name': counterpartyName,
      'counterparty_phone': counterpartyPhone,
      'transaction_at': transactionAt.toUtc().toIso8601String(),
      'status': status,
      'created_by': createdBy,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  static DateTime _fromUnixSeconds(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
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
      if (json.containsKey(key)) {
        if (json[key] == null) return null;
        return _readDateTime(json, [key]);
      }
    }

    return null;
  }
}
