class Transaction {
  const Transaction({
    required this.id,
    required this.accountId,
    required this.transactionType,
    required this.category,
    required this.amount,
    required this.currency,
    required this.transactionAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.description,
    this.referenceNumber,
    this.counterpartyName,
    this.counterpartyPhone,
    this.createdBy,
    this.deletedAt,
  });

  final String id;
  final String accountId;
  final String transactionType;
  final String category;
  final String amount;
  final String currency;
  final String? description;
  final String? referenceNumber;
  final String? counterpartyName;
  final String? counterpartyPhone;
  final DateTime transactionAt;
  final String status;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  Transaction copyWith({
    String? id,
    String? accountId,
    String? transactionType,
    String? category,
    String? amount,
    String? currency,
    String? description,
    bool clearDescription = false,
    String? referenceNumber,
    bool clearReferenceNumber = false,
    String? counterpartyName,
    bool clearCounterpartyName = false,
    String? counterpartyPhone,
    bool clearCounterpartyPhone = false,
    DateTime? transactionAt,
    String? status,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Transaction(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      transactionType: transactionType ?? this.transactionType,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: clearDescription ? null : description ?? this.description,
      referenceNumber: clearReferenceNumber
          ? null
          : referenceNumber ?? this.referenceNumber,
      counterpartyName: clearCounterpartyName
          ? null
          : counterpartyName ?? this.counterpartyName,
      counterpartyPhone: clearCounterpartyPhone
          ? null
          : counterpartyPhone ?? this.counterpartyPhone,
      transactionAt: transactionAt ?? this.transactionAt,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'Transaction('
        'id: $id, '
        'accountId: $accountId, '
        'transactionType: $transactionType, '
        'amount: $amount, '
        'currency: $currency, '
        'status: $status'
        ')';
  }
}
