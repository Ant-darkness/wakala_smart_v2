import '../domain/entities/debtor.dart';
import '../domain/repositories/debts_repository.dart';

class DebtsController {
  DebtsController({required this._repository});

  final DebtsRepository _repository;

  bool isLoading = false;
  bool isSaving = false;

  Object? error;

  List<Debtor> debtors = [];

  List<Debtor> unsettledDebtors = [];

  List<Debtor> overdueDebtors = [];

  int unsettledCount = 0;

  int overdueCount = 0;

  Future<void> loadDebtors({int limit = 100, int offset = 0}) async {
    isLoading = true;
    error = null;

    try {
      debtors = await _repository.getDebtors(limit: limit, offset: offset);

      unsettledCount = await _repository.countUnsettledDebtors();
      overdueCount = await _repository.countOverdueDebtors();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isLoading = false;
    }
  }

  Future<void> refresh() {
    return loadDebtors();
  }

  Future<Debtor?> getById(String id) {
    return _repository.getDebtorById(id);
  }

  Future<void> loadUnsettledDebtors() async {
    isLoading = true;
    error = null;

    try {
      unsettledDebtors = await _repository.getUnsettledDebtors();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isLoading = false;
    }
  }

  Future<void> loadOverdueDebtors() async {
    isLoading = true;
    error = null;

    try {
      overdueDebtors = await _repository.getOverdueDebtors();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isLoading = false;
    }
  }

  Future<List<Debtor>> search(String query) {
    return _repository.searchDebtors(query);
  }

  Future<void> create(Debtor debtor) async {
    isSaving = true;
    error = null;

    try {
      await _repository.createDebtor(debtor);
      await refresh();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  Future<void> update(Debtor debtor) async {
    isSaving = true;
    error = null;

    try {
      await _repository.updateDebtor(debtor);
      await refresh();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  Future<void> recordPayment({
    required String debtorId,
    required String paidAmount,
    required String balanceAmount,
    required bool settled,
  }) async {
    isSaving = true;
    error = null;

    try {
      await _repository.recordPayment(
        debtorId: debtorId,
        paidAmount: paidAmount,
        balanceAmount: balanceAmount,
        settled: settled,
      );

      await refresh();
      await loadUnsettledDebtors();
      await loadOverdueDebtors();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  Future<void> delete(String id) async {
    isSaving = true;
    error = null;

    try {
      await _repository.deleteDebtor(id);

      await refresh();
      await loadUnsettledDebtors();
      await loadOverdueDebtors();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  Stream<List<Debtor>> watchDebtors() {
    return _repository.watchDebtors();
  }

  Future<void> loadStatistics() async {
    error = null;

    try {
      unsettledCount = await _repository.countUnsettledDebtors();
      overdueCount = await _repository.countOverdueDebtors();
    } catch (exception) {
      error = exception;
      rethrow;
    }
  }
}
