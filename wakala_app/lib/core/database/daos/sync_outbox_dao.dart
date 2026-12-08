import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'sync_outbox_dao.g.dart';

@DriftAccessor(tables: [SyncOutbox])
class SyncOutboxDao extends DatabaseAccessor<AppDatabase>
    with _$SyncOutboxDaoMixin {
  SyncOutboxDao(super.db);

  Future<SyncOutboxData?> getById(String id) {
    return (select(
      syncOutbox,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<SyncOutboxData>> getPending({int limit = 100}) {
    return (select(syncOutbox)
          ..where((t) => t.status.equals('PENDING'))
          ..where(
            (t) =>
                t.nextRetryAt.isNull() |
                t.nextRetryAt.isSmallerOrEqualValue(
                  DateTime.now().millisecondsSinceEpoch,
                ),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<List<SyncOutboxData>> getByStatus(String status, {int limit = 100}) {
    return (select(syncOutbox)
          ..where((t) => t.status.equals(status))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<int> insertItem(SyncOutboxCompanion item) {
    return into(syncOutbox).insert(item);
  }

  Future<bool> updateItem(SyncOutboxCompanion item) {
    return update(syncOutbox).replace(item);
  }

  Future<int> deleteById(String id) {
    return (delete(syncOutbox)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteAcknowledgedBefore(int timestamp) {
    return (delete(syncOutbox)
          ..where((t) => t.status.equals('ACKNOWLEDGED'))
          ..where((t) => t.acknowledgedAt.isSmallerThanValue(timestamp)))
        .go();
  }

  Future<int> markAsAcknowledged(String id, int timestamp) {
    return (update(syncOutbox)..where((t) => t.id.equals(id))).write(
      SyncOutboxCompanion(
        status: const Value('ACKNOWLEDGED'),
        acknowledgedAt: Value(timestamp),
        updatedAt: Value(timestamp),
      ),
    );
  }

  Future<int> markAsRejected(String id, String error) {
    final now = DateTime.now().millisecondsSinceEpoch;

    return (update(syncOutbox)..where((t) => t.id.equals(id))).write(
      SyncOutboxCompanion(
        status: const Value('REJECTED'),
        lastError: Value(error),
        updatedAt: Value(now),
      ),
    );
  }

  Future<int> markAsConflict(String id, String error) {
    final now = DateTime.now().millisecondsSinceEpoch;

    return (update(syncOutbox)..where((t) => t.id.equals(id))).write(
      SyncOutboxCompanion(
        status: const Value('CONFLICT'),
        lastError: Value(error),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> scheduleRetry(
    String id, {
    required int nextRetryAt,
    required String error,
  }) async {
    await transaction(() async {
      final item = await getById(id);

      if (item == null) return;

      final now = DateTime.now().millisecondsSinceEpoch;

      await (update(syncOutbox)..where((t) => t.id.equals(id))).write(
        SyncOutboxCompanion(
          attempts: Value(item.attempts + 1),
          status: const Value('PENDING'),
          nextRetryAt: Value(nextRetryAt),
          lastError: Value(error),
          updatedAt: Value(now),
        ),
      );
    });
  }

  Future<int> getPendingCount() async {
    final count = countAll();

    final query = selectOnly(syncOutbox)
      ..addColumns([count])
      ..where(syncOutbox.status.equals('PENDING'));

    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Stream<List<SyncOutboxData>> watchPending() {
    return (select(syncOutbox)
          ..where((t) => t.status.equals('PENDING'))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }
}
