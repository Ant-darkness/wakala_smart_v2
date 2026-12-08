import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'expenses_dao.g.dart';

@DriftAccessor(tables: [Expenses])
class ExpensesDao extends DatabaseAccessor<AppDatabase>
    with _$ExpensesDaoMixin {
  ExpensesDao(super.db);

  Future<int> create(ExpensesCompanion expense) {
    return into(expenses).insert(expense);
  }

  Future<Expense?> getById(String id) {
    return (select(
      expenses,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<List<Expense>> getAll({int limit = 100, int offset = 0}) {
    return (select(expenses)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.expenseAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<Expense>> watchAll() {
    return (select(expenses)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.expenseAt)]))
        .watch();
  }

  Future<List<Expense>> getByCategory(String category) {
    return (select(expenses)
          ..where((t) => t.category.equals(category) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.expenseAt)]))
        .get();
  }

  Future<List<Expense>> getByDateRange({
    required int startAt,
    required int endAt,
  }) {
    return (select(expenses)
          ..where(
            (t) =>
                t.expenseAt.isBiggerOrEqualValue(startAt) &
                t.expenseAt.isSmallerOrEqualValue(endAt) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.expenseAt)]))
        .get();
  }

  Future<List<Expense>> getByAccount(String accountId) {
    return (select(expenses)
          ..where((t) => t.accountId.equals(accountId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.expenseAt)]))
        .get();
  }

  Future<int> updateExpense(ExpensesCompanion expense) {
    return (update(expenses)
          ..where((t) => t.id.equals(expense.id.value) & t.deletedAt.isNull()))
        .write(expense);
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      expenses,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      ExpensesCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
      ),
    );
  }

  Future<int> countAll() async {
    final count = expenses.id.count();

    final query = selectOnly(expenses)
      ..addColumns([count])
      ..where(expenses.deletedAt.isNull());

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
