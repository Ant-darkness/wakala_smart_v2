import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'debtors_dao.g.dart';

@DriftAccessor(tables: [Debtors])
class DebtorsDao extends DatabaseAccessor<AppDatabase> with _$DebtorsDaoMixin {
  DebtorsDao(super.db);

  Future<int> create(DebtorsCompanion debtor) {
    return into(debtors).insert(debtor);
  }

  Future<Debtor?> getById(String id) {
    return (select(
      debtors,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<List<Debtor>> getAll({int limit = 100, int offset = 0}) {
    return (select(debtors)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<Debtor>> watchAll() {
    return (select(debtors)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<Debtor>> getUnsettled() {
    return (select(debtors)
          ..where((t) => t.status.equals('UNSETTLED') & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]))
        .get();
  }

  Future<List<Debtor>> getOverdue(int currentTimestamp) {
    return (select(debtors)
          ..where(
            (t) =>
                t.dueDate.isSmallerThanValue(currentTimestamp) &
                t.status.equals('UNSETTLED') &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]))
        .get();
  }

  Future<List<Debtor>> searchByName(String query) {
    return (select(debtors)
          ..where((t) => t.customerName.contains(query) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.customerName)]))
        .get();
  }

  Future<int> updateDebtor(DebtorsCompanion debtor) {
    return (update(debtors)
          ..where((t) => t.id.equals(debtor.id.value) & t.deletedAt.isNull()))
        .write(debtor);
  }

  Future<int> recordPayment({
    required String id,
    required String paidAmount,
    required String balanceAmount,
    required int updatedAt,
    required bool settled,
  }) {
    return (update(debtors)..where(
          (t) =>
              t.id.equals(id) &
              t.deletedAt.isNull() &
              t.status.equals('UNSETTLED'),
        ))
        .write(
          DebtorsCompanion(
            paidAmount: Value(paidAmount),
            balanceAmount: Value(balanceAmount),
            status: Value(settled ? 'SETTLED' : 'UNSETTLED'),
            updatedAt: Value(updatedAt),
            settledAt: settled ? Value(updatedAt) : const Value.absent(),
          ),
        );
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(debtors)..where(
          (t) =>
              t.id.equals(id) &
              t.deletedAt.isNull() &
              t.status.equals('SETTLED'),
        ))
        .write(
          DebtorsCompanion(
            deletedAt: Value(deletedAt),
            updatedAt: Value(deletedAt),
          ),
        );
  }

  Future<int> countUnsettled() async {
    final count = debtors.id.count();

    final query = selectOnly(debtors)
      ..addColumns([count])
      ..where(debtors.status.equals('UNSETTLED') & debtors.deletedAt.isNull());

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }

  Future<int> countOverdue(int currentTimestamp) async {
    final count = debtors.id.count();

    final query = selectOnly(debtors)
      ..addColumns([count])
      ..where(
        debtors.dueDate.isSmallerThanValue(currentTimestamp) &
            debtors.status.equals('UNSETTLED') &
            debtors.deletedAt.isNull(),
      );

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
