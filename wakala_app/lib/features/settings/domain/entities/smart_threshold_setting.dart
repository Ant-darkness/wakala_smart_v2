class SmartThresholdSetting {
  const SmartThresholdSetting({
    required this.id,
    required this.name,
    required this.amount,
    this.enabled = true,
    this.description,
    this.updatedAt,
  });

  final String id;
  final String name;

  /// Monetary threshold represented as a decimal string.
  final String amount;

  final bool enabled;
  final String? description;
  final DateTime? updatedAt;

  SmartThresholdSetting copyWith({
    String? id,
    String? name,
    String? amount,
    bool? enabled,
    String? description,
    DateTime? updatedAt,
  }) {
    return SmartThresholdSetting(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      enabled: enabled ?? this.enabled,
      description: description ?? this.description,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
