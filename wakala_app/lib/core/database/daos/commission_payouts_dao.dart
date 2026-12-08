import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'commission_payouts_dao.g.dart';

@DriftAccessor(tables: [CommissionPayouts])
class CommissionPayoutsDao extends DatabaseAccessor<AppDatabase>
    with _$CommissionPayoutsDaoMixin {
  CommissionPayoutsDao(super.db);

  Future<int> create(CommissionPayoutsCompanion payout) {
    return into(commissionPayouts).insert(payout);
  }

  Future<CommissionPayout?> getById(String id) {
    return (select(
      commissionPayouts,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<List<CommissionPayout>> getAll({int limit = 100, int offset = 0}) {
    return (select(commissionPayouts)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<CommissionPayout>> watchAll() {
    return (select(commissionPayouts)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<CommissionPayout>> getPending() {
    return (select(commissionPayouts)
          ..where((t) => t.status.equals('PENDING') & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<List<CommissionPayout>> getByUser(String userId) {
    return (select(commissionPayouts)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<List<CommissionPayout>> getByOperationalLine(
    String operationalLineId,
  ) {
    return (select(commissionPayouts)
          ..where(
            (t) =>
                t.operationalLineId.equals(operationalLineId) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<int> markAsPaid({
    required String id,
    required int paidAt,
    required int updatedAt,
    String? referenceNumber,
  }) {
    return (update(commissionPayouts)..where(
          (t) =>
              t.id.equals(id) &
              t.status.equals('PENDING') &
              t.deletedAt.isNull(),
        ))
        .write(
          CommissionPayoutsCompanion(
            status: const Value('PAID'),
            paidAt: Value(paidAt),
            updatedAt: Value(updatedAt),
            referenceNumber: referenceNumber == null
                ? const Value.absent()
                : Value(referenceNumber),
          ),
        );
  }

  Future<int> updatePayout(CommissionPayoutsCompanion payout) {
    return (update(commissionPayouts)
          ..where((t) => t.id.equals(payout.id.value) & t.deletedAt.isNull()))
        .write(payout);
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      commissionPayouts,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      CommissionPayoutsCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
      ),
    );
  }

  Future<int> countPending() async {
    final count = commissionPayouts.id.count();

    final query = selectOnly(commissionPayouts)
      ..addColumns([count])
      ..where(
        commissionPayouts.status.equals('PENDING') &
            commissionPayouts.deletedAt.isNull(),
      );

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
