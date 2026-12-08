class OperationalLine {
  const OperationalLine({
    required this.id,
    required this.name,
    this.code,
    this.description,
    this.commissionRate = '0',
    this.status = 'ACTIVE',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final String? code;
  final String? description;

  /// Commission rate stored as a decimal string.
  final String commissionRate;

  final String status;
  final bool isActive;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  OperationalLine copyWith({
    String? id,
    String? name,
    String? code,
    String? description,
    String? commissionRate,
    String? status,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearCode = false,
    bool clearDescription = false,
    bool clearDeletedAt = false,
  }) {
    return OperationalLine(
      id: id ?? this.id,
      name: name ?? this.name,
      code: clearCode ? null : code ?? this.code,
      description: clearDescription ? null : description ?? this.description,
      commissionRate: commissionRate ?? this.commissionRate,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'OperationalLine('
        'id: $id, '
        'name: $name, '
        'code: $code, '
        'commissionRate: $commissionRate, '
        'isActive: $isActive'
        ')';
  }
}
