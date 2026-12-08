import '../entities/debtor.dart';

abstract interface class DebtsRepository {
  Future<List<Debtor>> getDebtors({int limit = 100, int offset = 0});

  Stream<List<Debtor>> watchDebtors();

  Future<Debtor?> getDebtorById(String id);

  Future<List<Debtor>> getUnsettledDebtors();

  Future<List<Debtor>> getOverdueDebtors();

  Future<List<Debtor>> searchDebtors(String query);

  Future<void> createDebtor(Debtor debtor);

  Future<void> updateDebtor(Debtor debtor);

  Future<void> recordPayment({
    required String debtorId,
    required String paidAmount,
    required String balanceAmount,
    required bool settled,
  });

  Future<void> deleteDebtor(String id);

  Future<int> countUnsettledDebtors();

  Future<int> countOverdueDebtors();
}
