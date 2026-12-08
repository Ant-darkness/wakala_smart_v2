import '../entities/expense.dart';

abstract interface class ExpensesRepository {
  Future<List<Expense>> getExpenses({int limit = 100, int offset = 0});

  Stream<List<Expense>> watchExpenses();

  Future<Expense?> getExpenseById(String id);

  Future<List<Expense>> getExpensesByCategory(String category);

  Future<List<Expense>> getExpensesByDateRange({
    required DateTime startAt,
    required DateTime endAt,
  });

  Future<List<Expense>> getExpensesByAccount(String accountId);

  Future<void> createExpense(Expense expense);

  Future<void> updateExpense(Expense expense);

  Future<void> deleteExpense(String id);

  Future<int> countExpenses();
}
