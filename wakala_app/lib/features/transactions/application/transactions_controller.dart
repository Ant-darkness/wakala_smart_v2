import '../domain/entities/transaction.dart' as domain;
import '../domain/entities/transaction_sync_summary.dart';
import '../domain/repositories/transactions_repository.dart';

class TransactionsController {
  TransactionsController({required this._repository});

  final TransactionsRepository _repository;

  bool isLoading = false;
  Object? error;
  List<domain.Transaction> transactions = [];

  Future<void> loadTransactions({int limit = 50, int offset = 0}) async {
    isLoading = true;
    error = null;

    try {
      transactions = await _repository.getTransactions(
        limit: limit,
        offset: offset,
      );
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isLoading = false;
    }
  }

  Future<void> refresh() {
    return loadTransactions();
  }

  Future<domain.Transaction?> getById(String id) {
    return _repository.getTransactionById(id);
  }

  Future<void> create(domain.Transaction transaction) async {
    await _repository.createTransaction(transaction);
    await refresh();
  }

  Future<void> update(domain.Transaction transaction) async {
    await _repository.updateTransaction(transaction);
    await refresh();
  }

  Future<void> delete(String id) async {
    await _repository.deleteTransaction(id);
    await refresh();
  }

  Future<List<domain.Transaction>> search({
    String? query,
    String? type,
    String? accountId,
    DateTime? startAt,
    DateTime? endAt,
    int limit = 50,
  }) {
    return _repository.searchTransactions(
      query: query,
      type: type,
      accountId: accountId,
      startAt: startAt,
      endAt: endAt,
      limit: limit,
    );
  }

  Future<TransactionSyncSummary> getSyncSummary() {
    return _repository.getSyncSummary();
  }

  Stream<List<domain.Transaction>> watchTransactions() {
    return _repository.watchTransactions();
  }
}
