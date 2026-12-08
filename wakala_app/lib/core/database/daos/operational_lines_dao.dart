import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'operational_lines_dao.g.dart';

@DriftAccessor(tables: [OperationalLines])
class OperationalLinesDao extends DatabaseAccessor<AppDatabase>
    with _$OperationalLinesDaoMixin {
  OperationalLinesDao(super.db);

  Future<int> create(OperationalLinesCompanion line) {
    return into(operationalLines).insert(line);
  }

  Future<OperationalLine?> getById(String id) {
    return (select(
      operationalLines,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<List<OperationalLine>> getAll({int limit = 100, int offset = 0}) {
    return (select(operationalLines)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<OperationalLine>> watchAll() {
    return (select(operationalLines)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<OperationalLine>> getActive() {
    return (select(operationalLines)
          ..where((t) => t.isActive.equals(true) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Future<OperationalLine?> getByCode(String code) {
    return (select(operationalLines)
          ..where((t) => t.code.equals(code) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<int> updateLine(OperationalLinesCompanion line) {
    return (update(operationalLines)
          ..where((t) => t.id.equals(line.id.value) & t.deletedAt.isNull()))
        .write(line);
  }

  Future<int> setActive({
    required String id,
    required bool isActive,
    required int updatedAt,
  }) {
    return (update(
      operationalLines,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      OperationalLinesCompanion(
        isActive: Value(isActive),
        status: Value(isActive ? 'ACTIVE' : 'INACTIVE'),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      operationalLines,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      OperationalLinesCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
        isActive: const Value(false),
        status: const Value('INACTIVE'),
      ),
    );
  }

  Future<int> countActive() async {
    final count = operationalLines.id.count();

    final query = selectOnly(operationalLines)
      ..addColumns([count])
      ..where(
        operationalLines.isActive.equals(true) &
            operationalLines.deletedAt.isNull(),
      );

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
