class NetworkFloat {
  const NetworkFloat({
    required this.id,
    required this.networkId,
    required this.amount,
    this.currency = 'TZS',
    this.updatedAt,
  });

  final String id;
  final String networkId;

  /// Monetary amount represented as a decimal string.
  final String amount;

  final String currency;
  final DateTime? updatedAt;

  NetworkFloat copyWith({
    String? id,
    String? networkId,
    String? amount,
    String? currency,
    DateTime? updatedAt,
  }) {
    return NetworkFloat(
      id: id ?? this.id,
      networkId: networkId ?? this.networkId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'NetworkFloat('
        'id: $id, '
        'networkId: $networkId, '
        'amount: $amount, '
        'currency: $currency'
        ')';
  }
}
