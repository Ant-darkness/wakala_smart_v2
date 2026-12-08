import '../../domain/entities/account_balance.dart';

import 'financial_account_model.dart';

class AccountBalanceModel extends AccountBalance {
  const AccountBalanceModel({
    required super.accountId,
    required super.currency,
    required super.openingBalance,
    required super.currentBalance,
    required super.updatedAt,
  });

  factory AccountBalanceModel.fromAccount(FinancialAccountModel account) {
    return AccountBalanceModel(
      accountId: account.id,
      currency: account.currency,
      openingBalance: account.openingBalance,
      currentBalance: account.currentBalance,
      updatedAt: account.updatedAt,
    );
  }

  factory AccountBalanceModel.fromJson(Map<String, dynamic> json) {
    final accountId = _readString(json, ['account_id', 'accountId', 'id']);

    if (accountId.isEmpty) {
      throw const FormatException(
        'Account balance response must contain an account id.',
      );
    }

    return AccountBalanceModel(
      accountId: accountId,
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
      updatedAt: _readDateTime(json, ['updated_at', 'updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'account_id': accountId,
      'currency': currency,
      'opening_balance': openingBalance,
      'current_balance': currentBalance,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  static String _readString(
    Map<String, dynamic> json,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) return value.toString();
    }
    return fallback;
  }

  static DateTime _readDateTime(Map<String, dynamic> json, List<String> keys) {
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

    throw const FormatException(
      'Account balance response is missing updated_at.',
    );
  }

  static DateTime _fromUnixTimestamp(int timestamp) {
    final milliseconds = timestamp.abs() < 100000000000
        ? timestamp * 1000
        : timestamp;

    return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  }
}
