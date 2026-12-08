import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'notifications_dao.g.dart';

@DriftAccessor(tables: [AppNotifications])
class NotificationsDao extends DatabaseAccessor<AppDatabase>
    with _$NotificationsDaoMixin {
  NotificationsDao(super.db);

  Future<int> create(AppNotificationsCompanion notification) {
    return into(appNotifications).insert(notification);
  }

  Future<AppNotification?> getById(String id) {
    return (select(
      appNotifications,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<AppNotification>> getAll({int limit = 100, int offset = 0}) {
    return (select(appNotifications)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<AppNotification>> watchAll() {
    return (select(
      appNotifications,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  Future<List<AppNotification>> getUnread() {
    return (select(appNotifications)
          ..where((t) => t.isRead.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<int> markAsRead({required String id, required int readAt}) {
    return (update(
      appNotifications,
    )..where((t) => t.id.equals(id) & t.isRead.equals(false))).write(
      AppNotificationsCompanion(
        isRead: const Value(true),
        readAt: Value(readAt),
        updatedAt: Value(readAt),
      ),
    );
  }

  Future<int> markAllAsRead(int readAt) {
    return (update(
      appNotifications,
    )..where((t) => t.isRead.equals(false))).write(
      AppNotificationsCompanion(
        isRead: const Value(true),
        readAt: Value(readAt),
        updatedAt: Value(readAt),
      ),
    );
  }

  Future<int> deleteById(String id) {
    return (delete(appNotifications)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteReadBefore(int timestamp) {
    return (delete(appNotifications)..where(
          (t) => t.isRead.equals(true) & t.readAt.isSmallerThanValue(timestamp),
        ))
        .go();
  }

  Future<int> countUnread() async {
    final count = appNotifications.id.count();

    final query = selectOnly(appNotifications)
      ..addColumns([count])
      ..where(appNotifications.isRead.equals(false));

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
