import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'capital_injections_dao.g.dart';

@DriftAccessor(tables: [CapitalInjections])
class CapitalInjectionsDao extends DatabaseAccessor<AppDatabase>
    with _$CapitalInjectionsDaoMixin {
  CapitalInjectionsDao(super.db);

  Future<List<CapitalInjection>> getAll({int limit = 100, int offset = 0}) {
    return (select(capitalInjections)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.injectedAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<CapitalInjection>> watchAll() {
    return (select(capitalInjections)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.injectedAt)]))
        .watch();
  }

  Future<CapitalInjection?> getById(String id) {
    return (select(
      capitalInjections,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<int> create(CapitalInjectionsCompanion injection) {
    return into(capitalInjections).insert(injection);
  }

  Future<int> updateInjection(CapitalInjectionsCompanion injection) {
    return (update(
          capitalInjections,
        )..where((t) => t.id.equals(injection.id.value) & t.deletedAt.isNull()))
        .write(injection);
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      capitalInjections,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      CapitalInjectionsCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
      ),
    );
  }

  Future<int> countAll() async {
    final count = capitalInjections.id.count();

    final query = selectOnly(capitalInjections)
      ..addColumns([count])
      ..where(capitalInjections.deletedAt.isNull());

    return query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
