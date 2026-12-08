import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'accounts_dao.g.dart';

@DriftAccessor(tables: [Accounts])
class AccountsDao extends DatabaseAccessor<AppDatabase>
    with _$AccountsDaoMixin {
  AccountsDao(super.db);

  Future<List<Account>> getAll() {
    return (select(accounts)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Stream<List<Account>> watchAll() {
    return (select(accounts)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<Account?> getById(String id) {
    return (select(
      accounts,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<Account?> getByName(String name) {
    return (select(accounts)
          ..where((t) => t.name.equals(name) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<int> create(AccountsCompanion account) {
    return into(accounts).insert(account);
  }

  Future<int> updateAccount(AccountsCompanion account) {
    return (update(
      accounts,
    )..where((t) => t.id.equals(account.id.value))).write(account);
  }

  Future<int> updateBalance({
    required String id,
    required String balance,
    required int updatedAt,
  }) {
    return (update(accounts)..where((t) => t.id.equals(id))).write(
      AccountsCompanion(
        currentBalance: Value(balance),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      accounts,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      AccountsCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
      ),
    );
  }

  Future<bool> exists(String id) async {
    final account = await getById(id);
    return account != null;
  }

  Future<int> countActive() async {
    final count = accounts.id.count();

    final query = selectOnly(accounts)
      ..addColumns([count])
      ..where(accounts.deletedAt.isNull() & accounts.isActive.equals(true));

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
