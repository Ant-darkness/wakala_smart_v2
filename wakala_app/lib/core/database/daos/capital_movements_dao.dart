import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'capital_movements_dao.g.dart';

@DriftAccessor(tables: [CapitalMovements])
class CapitalMovementsDao extends DatabaseAccessor<AppDatabase>
    with _$CapitalMovementsDaoMixin {
  CapitalMovementsDao(super.db);

  Future<List<CapitalMovement>> getAll({int limit = 100, int offset = 0}) {
    return (select(capitalMovements)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.movementAt)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<CapitalMovement>> watchAll() {
    return (select(capitalMovements)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.movementAt)]))
        .watch();
  }

  Future<CapitalMovement?> getById(String id) {
    return (select(
      capitalMovements,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<List<CapitalMovement>> getByType(String movementType) {
    return (select(capitalMovements)
          ..where(
            (t) => t.movementType.equals(movementType) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.movementAt)]))
        .get();
  }

  Future<int> create(CapitalMovementsCompanion movement) {
    return into(capitalMovements).insert(movement);
  }

  Future<int> updateMovement(CapitalMovementsCompanion movement) {
    return (update(capitalMovements)
          ..where((t) => t.id.equals(movement.id.value) & t.deletedAt.isNull()))
        .write(movement);
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      capitalMovements,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      CapitalMovementsCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
      ),
    );
  }

  Future<int> countAll() async {
    final count = capitalMovements.id.count();

    final query = selectOnly(capitalMovements)
      ..addColumns([count])
      ..where(capitalMovements.deletedAt.isNull());

    return query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
