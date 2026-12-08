import '../models/expense_model.dart';

typedef FetchExpensesCallback = Future<List<Map<String, dynamic>>> Function({
  required bool forceRefresh,
});

class ExpensesRemoteDatasource {
  const ExpensesRemoteDatasource({required this.fetchExpenses});

  final FetchExpensesCallback fetchExpenses;

  Future<List<ExpenseModel>> getExpenses({bool forceRefresh = false}) async {
    final response = await fetchExpenses(forceRefresh: forceRefresh);

    return response.map(ExpenseModel.fromJson).toList(growable: false);
  }
}
