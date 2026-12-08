class AccountType {
  const AccountType(this.code);

  final String code;

  static const AccountType cash = AccountType('CASH');

  factory AccountType.fromCode(String? code) {
    final normalized = code?.trim().toUpperCase();

    if (normalized == null || normalized.isEmpty) {
      return cash;
    }

    return AccountType(normalized);
  }

  String get displayName {
    switch (code) {
      case 'CASH':
        return 'Cash';
      default:
        return code;
    }
  }

  bool get isCash => code == 'CASH';

  @override
  bool operator ==(Object other) {
    return other is AccountType && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}
