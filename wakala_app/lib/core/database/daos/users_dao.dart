import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'users_dao.g.dart';

@DriftAccessor(tables: [Users])
class UsersDao extends DatabaseAccessor<AppDatabase> with _$UsersDaoMixin {
  UsersDao(super.db);

  Future<int> create(UsersCompanion user) {
    return into(users).insert(user);
  }

  Future<User?> getById(String id) {
    return (select(
      users,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<User?> getByUsername(String username) {
    return (select(users)
          ..where((t) => t.username.equals(username) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<User?> getByPhoneNumber(String phoneNumber) {
    return (select(users)..where(
          (t) => t.phoneNumber.equals(phoneNumber) & t.deletedAt.isNull(),
        ))
        .getSingleOrNull();
  }

  Future<User?> getByEmail(String email) {
    return (select(users)
          ..where((t) => t.email.equals(email) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<List<User>> getAll({int limit = 100, int offset = 0}) {
    return (select(users)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.fullName)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<User>> watchAll() {
    return (select(users)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.fullName)]))
        .watch();
  }

  Future<List<User>> getActive() {
    return (select(users)
          ..where(
            (t) =>
                t.isActive.equals(true) &
                t.deletedAt.isNull() &
                t.status.equals('ACTIVE'),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.fullName)]))
        .get();
  }

  Future<int> updateUser(UsersCompanion user) {
    return (update(users)
          ..where((t) => t.id.equals(user.id.value) & t.deletedAt.isNull()))
        .write(user);
  }

  Future<int> updateLastLogin({
    required String id,
    required int lastLoginAt,
    required int updatedAt,
  }) {
    return (update(users)..where((t) => t.id.equals(id))).write(
      UsersCompanion(
        lastLoginAt: Value(lastLoginAt),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> setActive({
    required String id,
    required bool isActive,
    required int updatedAt,
  }) {
    return (update(
      users,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      UsersCompanion(
        isActive: Value(isActive),
        status: Value(isActive ? 'ACTIVE' : 'INACTIVE'),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      users,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      UsersCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
        isActive: const Value(false),
        status: const Value('DELETED'),
      ),
    );
  }

  Future<int> countActive() async {
    final count = users.id.count();

    final query = selectOnly(users)
      ..addColumns([count])
      ..where(
        users.isActive.equals(true) &
            users.deletedAt.isNull() &
            users.status.equals('ACTIVE'),
      );

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
