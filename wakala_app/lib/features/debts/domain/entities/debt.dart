import 'debtor.dart';

class Debt {
  const Debt({required this.debtor});

  final Debtor debtor;

  String get id => debtor.id;

  String get customerName => debtor.customerName;

  String get totalAmount => debtor.totalAmount;

  String get paidAmount => debtor.paidAmount;

  String get balanceAmount => debtor.balanceAmount;

  String get status => debtor.status;

  DateTime? get dueDate => debtor.dueDate;

  bool get isSettled => debtor.isSettled;

  bool get isOverdue => debtor.isOverdue;
}
