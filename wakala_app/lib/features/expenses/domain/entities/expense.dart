class Expense {
  const Expense({
    required this.id,
    this.accountId,
    required this.category,
    required this.amount,
    this.currency = 'TZS',
    this.description,
    this.paidTo,
    this.receiptPath,
    required this.expenseAt,
    this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.syncStatus = 'PENDING',
    this.syncVersion = 1,
  });

  final String id;
  final String? accountId;
  final String category;
  final String amount;
  final String currency;
  final String? description;
  final String? paidTo;
  final String? receiptPath;

  final DateTime expenseAt;
  final String? createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  final String syncStatus;
  final int syncVersion;

  bool get isDeleted => deletedAt != null;

  bool get isSynced => syncStatus == 'SYNCED';

  bool get isPendingSync => syncStatus == 'PENDING';

  Expense copyWith({
    String? id,
    String? accountId,
    String? category,
    String? amount,
    String? currency,
    String? description,
    String? paidTo,
    String? receiptPath,
    DateTime? expenseAt,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? syncStatus,
    int? syncVersion,
    bool clearAccountId = false,
    bool clearDescription = false,
    bool clearPaidTo = false,
    bool clearReceiptPath = false,
    bool clearDeletedAt = false,
  }) {
    return Expense(
      id: id ?? this.id,
      accountId: clearAccountId ? null : accountId ?? this.accountId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: clearDescription ? null : description ?? this.description,
      paidTo: clearPaidTo ? null : paidTo ?? this.paidTo,
      receiptPath: clearReceiptPath ? null : receiptPath ?? this.receiptPath,
      expenseAt: expenseAt ?? this.expenseAt,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      syncVersion: syncVersion ?? this.syncVersion,
    );
  }

  @override
  String toString() {
    return 'Expense('
        'id: $id, '
        'category: $category, '
        'amount: $amount, '
        'currency: $currency, '
        'expenseAt: $expenseAt, '
        'syncStatus: $syncStatus)';
  }
}
