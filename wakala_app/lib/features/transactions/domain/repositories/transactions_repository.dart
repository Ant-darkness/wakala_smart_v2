import '../entities/transaction.dart';
import '../entities/transaction_sync_summary.dart';

abstract interface class TransactionsRepository {
  Future<List<Transaction>> getTransactions({int limit = 100, int offset = 0});

  Stream<List<Transaction>> watchTransactions();

  Future<Transaction?> getTransactionById(String id);

  Future<List<Transaction>> getTransactionsByAccount(String accountId);

  Future<List<Transaction>> getTransactionsByType(String type);

  Future<List<Transaction>> searchTransactions({
    String? query,
    String? type,
    String? accountId,
    DateTime? startAt,
    DateTime? endAt,
    int limit = 100,
  });

  Future<void> createTransaction(Transaction transaction);

  Future<void> updateTransaction(Transaction transaction);

  Future<void> deleteTransaction(String id);

  Future<TransactionSyncSummary> getSyncSummary();
}
