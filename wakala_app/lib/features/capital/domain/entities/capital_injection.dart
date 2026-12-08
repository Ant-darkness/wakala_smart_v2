class CapitalInjection {
  const CapitalInjection({
    required this.id,
    required this.amount,
    this.currency = 'TZS',
    this.source,
    this.referenceNumber,
    this.notes,
    this.createdBy,
    required this.injectedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String amount;
  final String currency;
  final String? source;
  final String? referenceNumber;
  final String? notes;
  final String? createdBy;
  final DateTime injectedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  CapitalInjection copyWith({
    String? id,
    String? amount,
    String? currency,
    String? source,
    bool clearSource = false,
    String? referenceNumber,
    bool clearReferenceNumber = false,
    String? notes,
    bool clearNotes = false,
    String? createdBy,
    bool clearCreatedBy = false,
    DateTime? injectedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return CapitalInjection(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      source: clearSource ? null : source ?? this.source,
      referenceNumber: clearReferenceNumber
          ? null
          : referenceNumber ?? this.referenceNumber,
      notes: clearNotes ? null : notes ?? this.notes,
      createdBy: clearCreatedBy ? null : createdBy ?? this.createdBy,
      injectedAt: injectedAt ?? this.injectedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'CapitalInjection(id: $id, amount: $amount, currency: $currency)';
  }
}
