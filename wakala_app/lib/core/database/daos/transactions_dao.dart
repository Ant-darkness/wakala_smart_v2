import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'transactions_dao.g.dart';

@DriftAccessor(tables: [Transactions])
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  Future<int> create(TransactionsCompanion transaction) {
    return into(transactions).insert(transaction);
  }

  Future<Transaction?> getById(String id) {
    return (select(
      transactions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<List<Transaction>> getAll({int limit = 100, int offset = 0}) {
    return (select(transactions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.transactionAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<Transaction>> watchAll() {
    return (select(transactions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.transactionAt)]))
        .watch();
  }

  Future<List<Transaction>> getByAccount(String accountId) {
    return (select(transactions)
          ..where((t) => t.accountId.equals(accountId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.transactionAt)]))
        .get();
  }

  Future<List<Transaction>> getByType(String type) {
    return (select(transactions)
          ..where((t) => t.transactionType.equals(type) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.transactionAt)]))
        .get();
  }

  Future<List<Transaction>> getByDateRange({
    required int startAt,
    required int endAt,
    int limit = 1000,
  }) {
    return (select(transactions)
          ..where(
            (t) =>
                t.transactionAt.isBiggerOrEqualValue(startAt) &
                t.transactionAt.isSmallerOrEqualValue(endAt) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.transactionAt)])
          ..limit(limit))
        .get();
  }

  Future<List<Transaction>> search({
    String? query,
    String? type,
    String? accountId,
    int? startAt,
    int? endAt,
    int limit = 100,
  }) {
    final statement = select(transactions)
      ..where((t) {
        Expression<bool> condition = t.deletedAt.isNull();

        if (query != null && query.trim().isNotEmpty) {
          final term = '%${query.trim()}%';
          condition =
              condition &
              (t.description.like(term) |
                  t.category.like(term) |
                  t.referenceNumber.like(term) |
                  t.counterpartyName.like(term));
        }

        if (type != null) {
          condition = condition & t.transactionType.equals(type);
        }

        if (accountId != null) {
          condition = condition & t.accountId.equals(accountId);
        }

        if (startAt != null) {
          condition = condition & t.transactionAt.isBiggerOrEqualValue(startAt);
        }

        if (endAt != null) {
          condition = condition & t.transactionAt.isSmallerOrEqualValue(endAt);
        }

        return condition;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.transactionAt)])
      ..limit(limit);

    return statement.get();
  }

  Future<int> updateTransaction(TransactionsCompanion transaction) {
    return (update(transactions)..where(
          (t) => t.id.equals(transaction.id.value) & t.deletedAt.isNull(),
        ))
        .write(transaction);
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      transactions,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      TransactionsCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
      ),
    );
  }

  Future<int> countAll() async {
    final count = transactions.id.count();

    final query = selectOnly(transactions)
      ..addColumns([count])
      ..where(transactions.deletedAt.isNull());

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
