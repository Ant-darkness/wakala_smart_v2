import 'package:drift/drift.dart' as drift;

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/expense.dart' as domain;

class ExpenseModel extends domain.Expense {
  const ExpenseModel({
    required super.id,
    super.accountId,
    required super.category,
    required super.amount,
    super.currency = 'TZS',
    super.description,
    super.paidTo,
    super.receiptPath,
    required super.expenseAt,
    super.createdBy,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    super.syncStatus = 'PENDING',
    super.syncVersion = 1,
  });

  factory ExpenseModel.fromDatabase(db.Expense expense) {
    return ExpenseModel(
      id: expense.id,
      accountId: expense.accountId,
      category: expense.category,
      amount: expense.amount,
      currency: expense.currency,
      description: expense.description,
      paidTo: expense.paidTo,
      receiptPath: expense.receiptPath,
      expenseAt: _fromUnixSeconds(expense.expenseAt),
      createdBy: expense.createdBy,
      createdAt: _fromUnixSeconds(expense.createdAt),
      updatedAt: _fromUnixSeconds(expense.updatedAt),
      deletedAt: expense.deletedAt == null
          ? null
          : _fromUnixSeconds(expense.deletedAt!),
      syncStatus: expense.syncStatus,
      syncVersion: expense.syncVersion,
    );
  }

  factory ExpenseModel.fromEntity(domain.Expense expense) {
    return ExpenseModel(
      id: expense.id,
      accountId: expense.accountId,
      category: expense.category,
      amount: expense.amount,
      currency: expense.currency,
      description: expense.description,
      paidTo: expense.paidTo,
      receiptPath: expense.receiptPath,
      expenseAt: expense.expenseAt,
      createdBy: expense.createdBy,
      createdAt: expense.createdAt,
      updatedAt: expense.updatedAt,
      deletedAt: expense.deletedAt,
      syncStatus: expense.syncStatus,
      syncVersion: expense.syncVersion,
    );
  }

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: _requiredString(json, 'id'),
      accountId: _nullableString(json, 'accountId', 'account_id'),
      category: _requiredString(json, 'category'),
      amount: _requiredString(json, 'amount'),
      currency: _stringValue(json, 'currency', defaultValue: 'TZS'),
      description: _nullableString(json, 'description'),
      paidTo: _nullableString(json, 'paidTo', 'paid_to'),
      receiptPath: _nullableString(json, 'receiptPath', 'receipt_path'),
      expenseAt: _dateTimeValue(json, 'expenseAt', 'expense_at'),
      createdBy: _nullableString(json, 'createdBy', 'created_by'),
      createdAt: _dateTimeValue(json, 'createdAt', 'created_at'),
      updatedAt: _dateTimeValue(json, 'updatedAt', 'updated_at'),
      deletedAt: _nullableDateTimeValue(json, 'deletedAt', 'deleted_at'),
      syncStatus: _stringValue(
        json,
        'syncStatus',
        alternateKey: 'sync_status',
        defaultValue: 'PENDING',
      ),
      syncVersion: _intValue(
        json,
        'syncVersion',
        alternateKey: 'sync_version',
        defaultValue: 1,
      ),
    );
  }

  db.ExpensesCompanion toCompanion() {
    return db.ExpensesCompanion(
      id: drift.Value(id),
      accountId: drift.Value(accountId),
      category: drift.Value(category),
      amount: drift.Value(amount),
      currency: drift.Value(currency),
      description: drift.Value(description),
      paidTo: drift.Value(paidTo),
      receiptPath: drift.Value(receiptPath),
      expenseAt: drift.Value(_toUnixSeconds(expenseAt)),
      createdBy: drift.Value(createdBy),
      createdAt: drift.Value(_toUnixSeconds(createdAt)),
      updatedAt: drift.Value(_toUnixSeconds(updatedAt)),
      deletedAt: drift.Value(_nullableUnixSeconds(deletedAt)),
      syncStatus: drift.Value(syncStatus),
      syncVersion: drift.Value(syncVersion),
    );
  }

  db.ExpensesCompanion toUpdateCompanion() {
    return db.ExpensesCompanion(
      id: drift.Value(id),
      accountId: drift.Value(accountId),
      category: drift.Value(category),
      amount: drift.Value(amount),
      currency: drift.Value(currency),
      description: drift.Value(description),
      paidTo: drift.Value(paidTo),
      receiptPath: drift.Value(receiptPath),
      expenseAt: drift.Value(_toUnixSeconds(expenseAt)),
      createdBy: drift.Value(createdBy),
      createdAt: drift.Value(_toUnixSeconds(createdAt)),
      updatedAt: drift.Value(_toUnixSeconds(updatedAt)),
      deletedAt: drift.Value(_nullableUnixSeconds(deletedAt)),
      syncStatus: drift.Value(syncStatus),
      syncVersion: drift.Value(syncVersion),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accountId': accountId,
      'category': category,
      'amount': amount,
      'currency': currency,
      'description': description,
      'paidTo': paidTo,
      'receiptPath': receiptPath,
      'expenseAt': _toUnixSeconds(expenseAt),
      'createdBy': createdBy,
      'createdAt': _toUnixSeconds(createdAt),
      'updatedAt': _toUnixSeconds(updatedAt),
      'deletedAt': _nullableUnixSeconds(deletedAt),
      'syncStatus': syncStatus,
      'syncVersion': syncVersion,
    };
  }

  static DateTime _fromUnixSeconds(int seconds) {
    return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }

  static int _toUnixSeconds(DateTime value) {
    return value.toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  static int? _nullableUnixSeconds(DateTime? value) {
    if (value == null) return null;
    return _toUnixSeconds(value);
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];

    if (value == null) {
      throw FormatException('Missing required field: $key');
    }

    return value.toString();
  }

  static String? _nullableString(
    Map<String, dynamic> json,
    String key, [
    String? alternateKey,
  ]) {
    final value =
        json[key] ?? (alternateKey == null ? null : json[alternateKey]);

    return value?.toString();
  }

  static String _stringValue(
    Map<String, dynamic> json,
    String key, {
    String? alternateKey,
    required String defaultValue,
  }) {
    final value =
        json[key] ?? (alternateKey == null ? null : json[alternateKey]);

    return value?.toString() ?? defaultValue;
  }

  static int _intValue(
    Map<String, dynamic> json,
    String key, {
    String? alternateKey,
    required int defaultValue,
  }) {
    final value =
        json[key] ?? (alternateKey == null ? null : json[alternateKey]);

    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value.toString()) ?? defaultValue;
  }

  static DateTime _dateTimeValue(
    Map<String, dynamic> json,
    String key,
    String alternateKey,
  ) {
    final value = json[key] ?? json[alternateKey];

    if (value == null) {
      throw FormatException('Missing required date field: $key');
    }

    if (value is int) return _fromUnixSeconds(value);
    if (value is num) return _fromUnixSeconds(value.toInt());

    final parsed = DateTime.tryParse(value.toString());

    if (parsed == null) {
      throw FormatException('Invalid date field: $key');
    }

    return parsed;
  }

  static DateTime? _nullableDateTimeValue(
    Map<String, dynamic> json,
    String key,
    String alternateKey,
  ) {
    final value = json[key] ?? json[alternateKey];

    if (value == null) return null;
    if (value is int) return _fromUnixSeconds(value);
    if (value is num) return _fromUnixSeconds(value.toInt());

    return DateTime.tryParse(value.toString());
  }
}
