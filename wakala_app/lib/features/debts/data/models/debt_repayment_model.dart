class DebtRepaymentModel {
  const DebtRepaymentModel({
    required this.debtorId,
    required this.paidAmount,
    required this.balanceAmount,
    required this.paymentAt,
    required this.settled,
  });

  final String debtorId;

  /// Monetary values are decimal strings.
  final String paidAmount;
  final String balanceAmount;

  final DateTime paymentAt;
  final bool settled;

  Map<String, dynamic> toJson() {
    return {
      'debtor_id': debtorId,
      'paid_amount': paidAmount,
      'balance_amount': balanceAmount,
      'payment_at': paymentAt.millisecondsSinceEpoch ~/ 1000,
      'settled': settled,
    };
  }

  factory DebtRepaymentModel.fromJson(Map<String, dynamic> json) {
    final paymentTimestamp = json['payment_at'] ?? json['paymentAt'];

    if (paymentTimestamp == null) {
      throw const FormatException('Missing payment timestamp.');
    }

    final int timestamp;

    if (paymentTimestamp is int) {
      timestamp = paymentTimestamp;
    } else if (paymentTimestamp is String) {
      final parsed = int.tryParse(paymentTimestamp);

      if (parsed == null) {
        throw const FormatException('Invalid payment timestamp.');
      }

      timestamp = parsed;
    } else {
      throw const FormatException('Invalid payment timestamp.');
    }

    return DebtRepaymentModel(
      debtorId: json['debtor_id'] as String? ?? json['debtorId'] as String,
      paidAmount:
          json['paid_amount']?.toString() ??
          json['paidAmount']?.toString() ??
          '0',
      balanceAmount:
          json['balance_amount']?.toString() ??
          json['balanceAmount']?.toString() ??
          '0',
      paymentAt: DateTime.fromMillisecondsSinceEpoch(timestamp * 1000),
      settled: json['settled'] as bool? ?? false,
    );
  }
}
