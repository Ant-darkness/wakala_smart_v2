import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'daily_registers_dao.g.dart';

@DriftAccessor(tables: [DailyRegisters])
class DailyRegistersDao extends DatabaseAccessor<AppDatabase>
    with _$DailyRegistersDaoMixin {
  DailyRegistersDao(super.db);

  Future<int> create(DailyRegistersCompanion register) {
    return into(dailyRegisters).insert(register);
  }

  Future<DailyRegister?> getById(String id) {
    return (select(
      dailyRegisters,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<DailyRegister?> getByDate(String date) {
    return (select(
      dailyRegisters,
    )..where((t) => t.registerDate.equals(date))).getSingleOrNull();
  }

  Future<List<DailyRegister>> getAll({int limit = 100, int offset = 0}) {
    return (select(dailyRegisters)
          ..orderBy([(t) => OrderingTerm.desc(t.registerDate)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<DailyRegister>> watchAll() {
    return (select(
      dailyRegisters,
    )..orderBy([(t) => OrderingTerm.desc(t.registerDate)])).watch();
  }

  Future<DailyRegister?> getOpenRegister() {
    return (select(dailyRegisters)
          ..where((t) => t.status.equals('OPEN'))
          ..orderBy([(t) => OrderingTerm.desc(t.openedAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<DailyRegister>> getOpenRegisters() {
    return (select(dailyRegisters)
          ..where((t) => t.status.equals('OPEN'))
          ..orderBy([(t) => OrderingTerm.desc(t.openedAt)]))
        .get();
  }

  Future<int> closeRegister({
    required String id,
    required String closingBalance,
    required String expectedBalance,
    required String actualBalance,
    required String variance,
    required String closedBy,
    required int closedAt,
    String? notes,
  }) {
    return (update(
      dailyRegisters,
    )..where((t) => t.id.equals(id) & t.status.equals('OPEN'))).write(
      DailyRegistersCompanion(
        closingBalance: Value(closingBalance),
        expectedBalance: Value(expectedBalance),
        actualBalance: Value(actualBalance),
        variance: Value(variance),
        status: const Value('CLOSED'),
        closedBy: Value(closedBy),
        closedAt: Value(closedAt),
        updatedAt: Value(closedAt),
        notes: notes == null ? const Value.absent() : Value(notes),
      ),
    );
  }

  Future<int> updateRegister(DailyRegistersCompanion register) {
    return (update(
      dailyRegisters,
    )..where((t) => t.id.equals(register.id.value))).write(register);
  }

  Future<int> countOpenRegisters() async {
    final count = dailyRegisters.id.count();

    final query = selectOnly(dailyRegisters)
      ..addColumns([count])
      ..where(dailyRegisters.status.equals('OPEN'));

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }

  Future<int> countClosedRegisters() async {
    final count = dailyRegisters.id.count();

    final query = selectOnly(dailyRegisters)
      ..addColumns([count])
      ..where(dailyRegisters.status.equals('CLOSED'));

    return await query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
