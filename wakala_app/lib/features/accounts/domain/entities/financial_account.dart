import 'account_type.dart';

class FinancialAccount {
  const FinancialAccount({
    required this.id,
    required this.name,
    required this.accountType,
    required this.currency,
    required this.openingBalance,
    required this.currentBalance,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.deletedAt,
  });

  final String id;
  final String name;
  final AccountType accountType;
  final String currency;
  final String openingBalance;
  final String currentBalance;
  final String? description;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  FinancialAccount copyWith({
    String? id,
    String? name,
    AccountType? accountType,
    String? currency,
    String? openingBalance,
    String? currentBalance,
    String? description,
    bool clearDescription = false,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return FinancialAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      accountType: accountType ?? this.accountType,
      currency: currency ?? this.currency,
      openingBalance: openingBalance ?? this.openingBalance,
      currentBalance: currentBalance ?? this.currentBalance,
      description: clearDescription ? null : description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'FinancialAccount('
        'id: $id, '
        'name: $name, '
        'accountType: $accountType, '
        'currency: $currency, '
        'currentBalance: $currentBalance, '
        'isActive: $isActive'
        ')';
  }
}
