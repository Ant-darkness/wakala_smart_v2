class AccountBalance {
  const AccountBalance({
    required this.accountId,
    required this.currency,
    required this.openingBalance,
    required this.currentBalance,
    required this.updatedAt,
  });

  final String accountId;
  final String currency;
  final String openingBalance;
  final String currentBalance;
  final DateTime updatedAt;

  AccountBalance copyWith({
    String? accountId,
    String? currency,
    String? openingBalance,
    String? currentBalance,
    DateTime? updatedAt,
  }) {
    return AccountBalance(
      accountId: accountId ?? this.accountId,
      currency: currency ?? this.currency,
      openingBalance: openingBalance ?? this.openingBalance,
      currentBalance: currentBalance ?? this.currentBalance,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'AccountBalance('
        'accountId: $accountId, '
        'currency: $currency, '
        'openingBalance: $openingBalance, '
        'currentBalance: $currentBalance, '
        'updatedAt: $updatedAt'
        ')';
  }
}
