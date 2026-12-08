import '../../../../core/database/daos/expenses_dao.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../datasources/expenses_remote_datasource.dart';
import '../models/expense_model.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  ExpensesRepositoryImpl({
    required this._expensesDao,
    required this._remoteDatasource,
  });

  final ExpensesDao _expensesDao;
  final ExpensesRemoteDatasource _remoteDatasource;

  @override
  Future<List<Expense>> getExpenses({int limit = 100, int offset = 0}) async {
    final records = await _expensesDao.getAll(limit: limit, offset: offset);

    return records.map(ExpenseModel.fromDatabase).toList(growable: false);
  }

  @override
  Stream<List<Expense>> watchExpenses() {
    return _expensesDao.watchAll().map(
      (records) =>
          records.map(ExpenseModel.fromDatabase).toList(growable: false),
    );
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    final record = await _expensesDao.getById(id);

    if (record == null) return null;

    return ExpenseModel.fromDatabase(record);
  }

  @override
  Future<List<Expense>> getExpensesByCategory(String category) async {
    final records = await _expensesDao.getByCategory(category);

    return records.map(ExpenseModel.fromDatabase).toList(growable: false);
  }

  @override
  Future<List<Expense>> getExpensesByDateRange({
    required DateTime startAt,
    required DateTime endAt,
  }) async {
    final records = await _expensesDao.getByDateRange(
      startAt: _toUnixSeconds(startAt),
      endAt: _toUnixSeconds(endAt),
    );

    return records.map(ExpenseModel.fromDatabase).toList(growable: false);
  }

  @override
  Future<List<Expense>> getExpensesByAccount(String accountId) async {
    final records = await _expensesDao.getByAccount(accountId);

    return records.map(ExpenseModel.fromDatabase).toList(growable: false);
  }

  @override
  Future<void> createExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);

    await _expensesDao.create(model.toCompanion());
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final model = ExpenseModel.fromEntity(expense);

    await _expensesDao.updateExpense(model.toUpdateCompanion());
  }

  @override
  Future<void> deleteExpense(String id) async {
    final now = DateTime.now().toUtc();

    await _expensesDao.softDelete(id: id, deletedAt: _toUnixSeconds(now));
  }

  @override
  Future<int> countExpenses() {
    return _expensesDao.countAll();
  }

  Future<List<Expense>> fetchRemoteExpenses({bool forceRefresh = false}) async {
    return _remoteDatasource.getExpenses(forceRefresh: forceRefresh);
  }

  int _toUnixSeconds(DateTime value) {
    return value.toUtc().millisecondsSinceEpoch ~/ 1000;
  }
}
