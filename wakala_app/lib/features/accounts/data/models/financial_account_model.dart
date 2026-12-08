import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/account_type.dart';
import '../../domain/entities/financial_account.dart';

class FinancialAccountModel extends FinancialAccount {
  const FinancialAccountModel({
    required super.id,
    required super.name,
    required super.accountType,
    required super.currency,
    required super.openingBalance,
    required super.currentBalance,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
    super.description,
    super.deletedAt,
  });

  factory FinancialAccountModel.fromDatabase(db.Account account) {
    return FinancialAccountModel(
      id: account.id,
      name: account.name,
      accountType: AccountType.fromCode(account.accountType),
      currency: account.currency,
      openingBalance: account.openingBalance,
      currentBalance: account.currentBalance,
      description: account.description,
      isActive: account.isActive,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        account.createdAt * 1000,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        account.updatedAt * 1000,
        isUtc: true,
      ),
      deletedAt: account.deletedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              account.deletedAt! * 1000,
              isUtc: true,
            ),
    );
  }

  factory FinancialAccountModel.fromEntity(FinancialAccount account) {
    return FinancialAccountModel(
      id: account.id,
      name: account.name,
      accountType: account.accountType,
      currency: account.currency,
      openingBalance: account.openingBalance,
      currentBalance: account.currentBalance,
      description: account.description,
      isActive: account.isActive,
      createdAt: account.createdAt,
      updatedAt: account.updatedAt,
      deletedAt: account.deletedAt,
    );
  }

  factory FinancialAccountModel.fromJson(Map<String, dynamic> json) {
    final id = _readString(json, ['id', 'account_id', 'accountId']);
    final name = _readString(json, ['name', 'account_name', 'accountName']);

    if (id.isEmpty || name.isEmpty) {
      throw const FormatException(
        'Account response must contain an id and name.',
      );
    }

    return FinancialAccountModel(
      id: id,
      name: name,
      accountType: AccountType.fromCode(
        _readString(json, ['account_type', 'accountType'], fallback: 'CASH'),
      ),
      currency: _readString(json, ['currency'], fallback: 'TZS'),
      openingBalance: _readString(json, [
        'opening_balance',
        'openingBalance',
      ], fallback: '0'),
      currentBalance: _readString(json, [
        'current_balance',
        'currentBalance',
        'balance',
      ], fallback: '0'),
      description: _readNullableString(json, ['description']),
      isActive: _readBool(json, [
        'is_active',
        'isActive',
        'active',
      ], fallback: true),
      createdAt: _readDateTime(json, ['created_at', 'createdAt']),
      updatedAt: _readDateTime(json, ['updated_at', 'updatedAt']),
      deletedAt: _readNullableDateTime(json, ['deleted_at', 'deletedAt']),
    );
  }

  db.AccountsCompanion toCompanion() {
    return db.AccountsCompanion(
      id: Value(id),
      name: Value(name),
      accountType: Value(accountType.code),
      currency: Value(currency),
      openingBalance: Value(openingBalance),
      currentBalance: Value(currentBalance),
      description: Value(description),
      isActive: Value(isActive),
      createdAt: Value(_toUnixSeconds(createdAt)),
      updatedAt: Value(_toUnixSeconds(updatedAt)),
      deletedAt: Value(deletedAt == null ? null : _toUnixSeconds(deletedAt!)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'account_type': accountType.code,
      'currency': currency,
      'opening_balance': openingBalance,
      'current_balance': currentBalance,
      'description': description,
      'is_active': isActive,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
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
        switch (value.toLowerCase().trim()) {
          case 'true':
          case '1':
          case 'yes':
          case 'active':
            return true;
          case 'false':
          case '0':
          case 'no':
          case 'inactive':
            return false;
        }
      }
    }

    return fallback;
  }

  static DateTime _readDateTime(Map<String, dynamic> json, List<String> keys) {
    final value = _readNullableDateTime(json, keys);
    if (value == null) {
      throw const FormatException(
        'Account response is missing a required timestamp.',
      );
    }
    return value;
  }

  static DateTime? _readNullableDateTime(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;

      if (value is int) {
        return _fromUnixTimestamp(value);
      }

      if (value is num) {
        return _fromUnixTimestamp(value.toInt());
      }

      if (value is String) {
        final parsedInt = int.tryParse(value);
        if (parsedInt != null) {
          return _fromUnixTimestamp(parsedInt);
        }

        final parsedDate = DateTime.tryParse(value);
        if (parsedDate != null) return parsedDate;
      }
    }

    return null;
  }

  static DateTime _fromUnixTimestamp(int timestamp) {
    final milliseconds = timestamp.abs() < 100000000000
        ? timestamp * 1000
        : timestamp;

    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }

  static int _toUnixSeconds(DateTime dateTime) {
    return dateTime.toUtc().millisecondsSinceEpoch ~/ 1000;
  }
}
