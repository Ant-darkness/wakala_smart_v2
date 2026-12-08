class Debtor {
  const Debtor({
    required this.id,
    required this.customerName,
    required this.totalAmount,
    required this.paidAmount,
    required this.balanceAmount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.customerPhone,
    this.dueDate,
    this.notes,
    this.createdBy,
    this.settledAt,
    this.deletedAt,
  });

  final String id;
  final String customerName;
  final String? customerPhone;

  /// Monetary values are decimal strings.
  final String totalAmount;
  final String paidAmount;
  final String balanceAmount;

  final DateTime? dueDate;
  final String status;
  final String? notes;
  final String? createdBy;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? settledAt;
  final DateTime? deletedAt;

  bool get isSettled => status == 'SETTLED';

  bool get isUnsettled => status == 'UNSETTLED';

  bool get isDeleted => deletedAt != null;

  bool get isOverdue {
    final deadline = dueDate;

    if (deadline == null || !isUnsettled || isDeleted) {
      return false;
    }

    return deadline.isBefore(DateTime.now());
  }

  Debtor copyWith({
    String? id,
    String? customerName,
    String? customerPhone,
    bool clearCustomerPhone = false,
    String? totalAmount,
    String? paidAmount,
    String? balanceAmount,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? status,
    String? notes,
    bool clearNotes = false,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? settledAt,
    bool clearSettledAt = false,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return Debtor(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhone: clearCustomerPhone
          ? null
          : customerPhone ?? this.customerPhone,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      balanceAmount: balanceAmount ?? this.balanceAmount,
      dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
      status: status ?? this.status,
      notes: clearNotes ? null : notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      settledAt: clearSettledAt ? null : settledAt ?? this.settledAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'Debtor('
        'id: $id, '
        'customerName: $customerName, '
        'totalAmount: $totalAmount, '
        'paidAmount: $paidAmount, '
        'balanceAmount: $balanceAmount, '
        'status: $status'
        ')';
  }
}
