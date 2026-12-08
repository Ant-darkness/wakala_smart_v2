import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/local_tables.dart';

part 'lipa_fee_rules_dao.g.dart';

@DriftAccessor(tables: [LipaFeeRules])
class LipaFeeRulesDao extends DatabaseAccessor<AppDatabase>
    with _$LipaFeeRulesDaoMixin {
  LipaFeeRulesDao(super.db);

  Future<List<LipaFeeRule>> getAll() {
    return (select(lipaFeeRules)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Future<List<LipaFeeRule>> getActive() {
    return (select(lipaFeeRules)
          ..where((t) => t.deletedAt.isNull() & t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.ruleName)]))
        .get();
  }

  Stream<List<LipaFeeRule>> watchAll() {
    return (select(lipaFeeRules)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<LipaFeeRule?> getById(String id) {
    return (select(
      lipaFeeRules,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<LipaFeeRule?> getByKey(String ruleKey) {
    return (select(lipaFeeRules)
          ..where((t) => t.ruleKey.equals(ruleKey) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  Future<int> create(LipaFeeRulesCompanion rule) {
    return into(lipaFeeRules).insert(rule);
  }

  Future<int> updateRule(LipaFeeRulesCompanion rule) {
    return (update(lipaFeeRules)
          ..where((t) => t.id.equals(rule.id.value) & t.deletedAt.isNull()))
        .write(rule);
  }

  Future<int> setActive({
    required String id,
    required bool isActive,
    required int updatedAt,
  }) {
    return (update(
      lipaFeeRules,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      LipaFeeRulesCompanion(
        isActive: Value(isActive),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<int> softDelete({required String id, required int deletedAt}) {
    return (update(
      lipaFeeRules,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      LipaFeeRulesCompanion(
        deletedAt: Value(deletedAt),
        updatedAt: Value(deletedAt),
        isActive: const Value(false),
      ),
    );
  }

  Future<int> countActive() async {
    final count = lipaFeeRules.id.count();

    final query = selectOnly(lipaFeeRules)
      ..addColumns([count])
      ..where(
        lipaFeeRules.deletedAt.isNull() & lipaFeeRules.isActive.equals(true),
      );

    return query.map((row) => row.read(count) ?? 0).getSingle();
  }
}
