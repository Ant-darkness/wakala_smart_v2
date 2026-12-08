class LipaFeeRule {
  const LipaFeeRule({
    required this.id,
    required this.ruleKey,
    required this.ruleName,
    required this.configuration,
    this.serviceCode,
    this.isActive = true,
    this.effectiveFrom,
    this.effectiveUntil,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String ruleKey;
  final String ruleName;
  final String configuration;
  final String? serviceCode;
  final bool isActive;
  final DateTime? effectiveFrom;
  final DateTime? effectiveUntil;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  LipaFeeRule copyWith({
    String? id,
    String? ruleKey,
    String? ruleName,
    String? configuration,
    String? serviceCode,
    bool clearServiceCode = false,
    bool? isActive,
    DateTime? effectiveFrom,
    bool clearEffectiveFrom = false,
    DateTime? effectiveUntil,
    bool clearEffectiveUntil = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return LipaFeeRule(
      id: id ?? this.id,
      ruleKey: ruleKey ?? this.ruleKey,
      ruleName: ruleName ?? this.ruleName,
      configuration: configuration ?? this.configuration,
      serviceCode: clearServiceCode ? null : serviceCode ?? this.serviceCode,
      isActive: isActive ?? this.isActive,
      effectiveFrom: clearEffectiveFrom
          ? null
          : effectiveFrom ?? this.effectiveFrom,
      effectiveUntil: clearEffectiveUntil
          ? null
          : effectiveUntil ?? this.effectiveUntil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
    );
  }

  @override
  String toString() {
    return 'LipaFeeRule(id: $id, key: $ruleKey, active: $isActive)';
  }
}
