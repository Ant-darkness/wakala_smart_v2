import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'master_capitals_dao.g.dart';

@DriftAccessor(tables: [MasterCapitals])
class MasterCapitalsDao extends DatabaseAccessor<AppDatabase>
    with _$MasterCapitalsDaoMixin {
  MasterCapitalsDao(super.db);

  Future<List<MasterCapital>> getAll() {
    return (select(masterCapitals)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Stream<List<MasterCapital>> watchAll() {
    return (select(masterCapitals)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<MasterCapital?> getById(String id) {
    return (select(
      masterCapitals,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<int> create(MasterCapitalsCompanion capital) {
    return into(masterCapitals).insert(capital);
  }

  Future<int> updateCapital(MasterCapitalsCompanion capital) {
    return (update(masterCapitals)
          ..where((t) => t.id.equals(capital.id.value) & t.deletedAt.isNull()))
        .write(capital);
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      masterCapitals,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      MasterCapitalsCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
      ),
    );
  }

  Future<int> countActive() async {
    final count = masterCapitals.id.count();

    final query = selectOnly(masterCapitals)
      ..addColumns([count])
      ..where(masterCapitals.deletedAt.isNull());

    return query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
