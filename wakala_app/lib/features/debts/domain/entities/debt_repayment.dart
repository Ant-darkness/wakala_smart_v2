class DebtRepayment {
  const DebtRepayment({
    required this.debtorId,
    required this.paidAmount,
    required this.balanceAmount,
    required this.paymentAt,
    required this.settled,
  });

  final String debtorId;
  final String paidAmount;
  final String balanceAmount;
  final DateTime paymentAt;
  final bool settled;

  DebtRepayment copyWith({
    String? debtorId,
    String? paidAmount,
    String? balanceAmount,
    DateTime? paymentAt,
    bool? settled,
  }) {
    return DebtRepayment(
      debtorId: debtorId ?? this.debtorId,
      paidAmount: paidAmount ?? this.paidAmount,
      balanceAmount: balanceAmount ?? this.balanceAmount,
      paymentAt: paymentAt ?? this.paymentAt,
      settled: settled ?? this.settled,
    );
  }

  @override
  String toString() {
    return 'DebtRepayment('
        'debtorId: $debtorId, '
        'paidAmount: $paidAmount, '
        'balanceAmount: $balanceAmount, '
        'paymentAt: $paymentAt, '
        'settled: $settled)';
  }
}
