import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'audit_logs_dao.g.dart';

@DriftAccessor(tables: [AuditLogs])
class AuditLogsDao extends DatabaseAccessor<AppDatabase>
    with _$AuditLogsDaoMixin {
  AuditLogsDao(super.db);

  Future<int> create(AuditLogsCompanion log) {
    return into(auditLogs).insert(log);
  }

  Future<List<AuditLog>> getAll({int limit = 100, int offset = 0}) {
    return (select(auditLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<AuditLog>> watchRecent({int limit = 50}) {
    return (select(auditLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  Future<List<AuditLog>> getByActor(String actorUserId, {int limit = 100}) {
    return (select(auditLogs)
          ..where((t) => t.actorUserId.equals(actorUserId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<List<AuditLog>> getByEntity({
    required String entityType,
    required String entityId,
    int limit = 100,
  }) {
    return (select(auditLogs)
          ..where(
            (t) =>
                t.entityType.equals(entityType) & t.entityId.equals(entityId),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<List<AuditLog>> getByDateRange({
    required int startAt,
    required int endAt,
    int limit = 500,
  }) {
    return (select(auditLogs)
          ..where(
            (t) =>
                t.createdAt.isBiggerOrEqualValue(startAt) &
                t.createdAt.isSmallerOrEqualValue(endAt),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<int> countAll() async {
    final count = auditLogs.id.count();

    final query = selectOnly(auditLogs)..addColumns([count]);

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
