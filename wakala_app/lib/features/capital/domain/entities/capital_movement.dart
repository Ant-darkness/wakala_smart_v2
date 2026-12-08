class CapitalMovement {
  const CapitalMovement({
    required this.id,
    required this.movementType,
    required this.amount,
    this.currency = 'TZS',
    this.description,
    this.referenceNumber,
    this.relatedAccountId,
    this.relatedNetworkId,
    this.createdBy,
    required this.movementAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String movementType;
  final String amount;
  final String currency;
  final String? description;
  final String? referenceNumber;
  final String? relatedAccountId;
  final String? relatedNetworkId;
  final String? createdBy;
  final DateTime movementAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  CapitalMovement copyWith({
    String? id,
    String? movementType,
    String? amount,
    String? currency,
    String? description,
    bool clearDescription = false,
    String? referenceNumber,
    bool clearReferenceNumber = false,
    String? relatedAccountId,
    bool clearRelatedAccountId = false,
    String? relatedNetworkId,
    bool clearRelatedNetworkId = false,
    String? createdBy,
    bool clearCreatedBy = false,
    DateTime? movementAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return CapitalMovement(
      id: id ?? this.id,
      movementType: movementType ?? this.movementType,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: clearDescription ? null : description ?? this.description,
      referenceNumber: clearReferenceNumber
          ? null
          : referenceNumber ?? this.referenceNumber,
      relatedAccountId: clearRelatedAccountId
          ? null
          : relatedAccountId ?? this.relatedAccountId,
      relatedNetworkId: clearRelatedNetworkId
          ? null
          : relatedNetworkId ?? this.relatedNetworkId,
      createdBy: clearCreatedBy ? null : createdBy ?? this.createdBy,
      movementAt: movementAt ?? this.movementAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'CapitalMovement(id: $id, type: $movementType, amount: $amount)';
  }
}
