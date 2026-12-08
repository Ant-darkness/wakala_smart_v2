import '../domain/entities/expense.dart';
import '../domain/repositories/expenses_repository.dart';

class ExpensesController {
  ExpensesController({required this._repository});

  final ExpensesRepository _repository;

  bool isLoading = false;
  bool isSaving = false;

  Object? error;

  List<Expense> expenses = [];

  int expenseCount = 0;

  Future<void> loadExpenses({int limit = 100, int offset = 0}) async {
    isLoading = true;
    error = null;

    try {
      expenses = await _repository.getExpenses(limit: limit, offset: offset);

      expenseCount = await _repository.countExpenses();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isLoading = false;
    }
  }

  Future<void> refresh() {
    return loadExpenses();
  }

  Stream<List<Expense>> watchExpenses() {
    return _repository.watchExpenses();
  }

  Future<Expense?> getExpenseById(String id) {
    return _repository.getExpenseById(id);
  }

  Future<List<Expense>> getByCategory(String category) {
    return _repository.getExpensesByCategory(category);
  }

  Future<List<Expense>> getByDateRange({
    required DateTime startAt,
    required DateTime endAt,
  }) {
    return _repository.getExpensesByDateRange(startAt: startAt, endAt: endAt);
  }

  Future<List<Expense>> getByAccount(String accountId) {
    return _repository.getExpensesByAccount(accountId);
  }

  Future<void> createExpense(Expense expense) async {
    isSaving = true;
    error = null;

    try {
      await _repository.createExpense(expense);
      await loadExpenses();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  Future<void> updateExpense(Expense expense) async {
    isSaving = true;
    error = null;

    try {
      await _repository.updateExpense(expense);
      await loadExpenses();
    } catch (exception) {
      error = exception;
      rethrow;
    } finally {
      isSaving = false;
    }
  }

  Future<void> deleteExpense(String id) async {
    error = null;

    try {
      await _repository.deleteExpense(id);
      await loadExpenses();
    } catch (exception) {
      error = exception;
      rethrow;
    }
  }

  Future<int> loadExpenseCount() async {
    expenseCount = await _repository.countExpenses();
    return expenseCount;
  }
}
