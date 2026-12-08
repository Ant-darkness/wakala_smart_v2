import 'package:drift/drift.dart';

import '../../../../core/database/daos/capital_injections_dao.dart';
import '../../../../core/database/daos/capital_movements_dao.dart';
import '../../../../core/database/daos/lipa_fee_rules_dao.dart';
import '../../../../core/database/daos/master_capitals_dao.dart';
import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/capital_injection.dart';
import '../../domain/entities/capital_movement.dart';
import '../../domain/entities/lipa_fee_rule.dart';
import '../../domain/entities/master_capital.dart';
import '../../domain/repositories/capital_repository.dart';
import '../models/capital_movement_model.dart';
import '../models/lipa_fee_rule_model.dart';
import '../models/master_capital_model.dart';

class CapitalRepositoryImpl implements CapitalRepository {
  CapitalRepositoryImpl({
    required this._masterCapitalsDao,
    required this._capitalMovementsDao,
    required this._capitalInjectionsDao,
    required this._lipaFeeRulesDao,
  });

  final MasterCapitalsDao _masterCapitalsDao;
  final CapitalMovementsDao _capitalMovementsDao;
  final CapitalInjectionsDao _capitalInjectionsDao;
  final LipaFeeRulesDao _lipaFeeRulesDao;

  int _now() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  // MASTER CAPITAL

  @override
  Future<List<MasterCapital>> getMasterCapitals() async {
    final rows = await _masterCapitalsDao.getAll();
    return rows.map(MasterCapitalModel.fromDatabase).toList();
  }

  @override
  Future<MasterCapital?> getMasterCapitalById(String id) async {
    final row = await _masterCapitalsDao.getById(id);
    return row == null ? null : MasterCapitalModel.fromDatabase(row);
  }

  @override
  Future<void> createMasterCapital(MasterCapital capital) async {
    final model = MasterCapitalModel.fromEntity(capital);
    await _masterCapitalsDao.create(model.toCompanion());
  }

  @override
  Future<void> updateMasterCapital(MasterCapital capital) async {
    final model = MasterCapitalModel.fromEntity(
      capital.copyWith(updatedAt: DateTime.now()),
    );

    await _masterCapitalsDao.updateCapital(
      db.MasterCapitalsCompanion(
        id: Value(model.id),
        amount: Value(model.amount),
        currency: Value(model.currency),
        description: Value(model.description),
        createdBy: Value(model.createdBy),
        updatedBy: Value(model.updatedBy),
        createdAt: Value(model.createdAt.millisecondsSinceEpoch ~/ 1000),
        updatedAt: Value(model.updatedAt.millisecondsSinceEpoch ~/ 1000),
        deletedAt: Value(model.deletedAt!.millisecondsSinceEpoch ~/ 1000),
      ),
    );
  }

  @override
  Future<void> deleteMasterCapital(String id) async {
    await _masterCapitalsDao.softDelete(id: id, deletedAt: _now());
  }

  @override
  Stream<List<MasterCapital>> watchMasterCapitals() {
    return _masterCapitalsDao.watchAll().map(
      (rows) => rows.map(MasterCapitalModel.fromDatabase).toList(),
    );
  }

  // CAPITAL MOVEMENTS

  @override
  Future<List<CapitalMovement>> getCapitalMovements({
    int limit = 100,
    int offset = 0,
  }) async {
    final rows = await _capitalMovementsDao.getAll(
      limit: limit,
      offset: offset,
    );

    return rows.map(CapitalMovementModel.fromDatabase).toList();
  }

  @override
  Future<CapitalMovement?> getCapitalMovementById(String id) async {
    final row = await _capitalMovementsDao.getById(id);
    return row == null ? null : CapitalMovementModel.fromDatabase(row);
  }

  @override
  Future<void> createCapitalMovement(CapitalMovement movement) async {
    final model = CapitalMovementModel.fromEntity(movement);
    await _capitalMovementsDao.create(model.toCompanion());
  }

  @override
  Future<void> updateCapitalMovement(CapitalMovement movement) async {
    final model = CapitalMovementModel.fromEntity(
      movement.copyWith(updatedAt: DateTime.now()),
    );

    await _capitalMovementsDao.updateMovement(
      db.CapitalMovementsCompanion(
        id: Value(model.id),
        movementType: Value(model.movementType),
        amount: Value(model.amount),
        currency: Value(model.currency),
        description: Value(model.description),
        referenceNumber: Value(model.referenceNumber),
        relatedAccountId: Value(model.relatedAccountId),
        relatedNetworkId: Value(model.relatedNetworkId),
        createdBy: Value(model.createdBy),
        movementAt: Value(model.movementAt.millisecondsSinceEpoch ~/ 1000),
        createdAt: Value(model.createdAt.millisecondsSinceEpoch ~/ 1000),
        updatedAt: Value(model.updatedAt.millisecondsSinceEpoch ~/ 1000),
        deletedAt: Value(model.deletedAt!.millisecondsSinceEpoch ~/ 1000),
      ),
    );
  }

  @override
  Future<void> deleteCapitalMovement(String id) async {
    await _capitalMovementsDao.softDelete(id: id, deletedAt: _now());
  }

  @override
  Stream<List<CapitalMovement>> watchCapitalMovements() {
    return _capitalMovementsDao.watchAll().map(
      (rows) => rows.map(CapitalMovementModel.fromDatabase).toList(),
    );
  }

  // CAPITAL INJECTIONS

  @override
  Future<List<CapitalInjection>> getCapitalInjections({
    int limit = 100,
    int offset = 0,
  }) async {
    final rows = await _capitalInjectionsDao.getAll(
      limit: limit,
      offset: offset,
    );

    return rows
        .map(
          (row) => CapitalInjection(
            id: row.id,
            amount: row.amount,
            currency: row.currency,
            source: row.source,
            referenceNumber: row.referenceNumber,
            notes: row.notes,
            createdBy: row.createdBy,
            injectedAt: DateTime.fromMillisecondsSinceEpoch(
              row.injectedAt * 1000,
            ),
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              row.createdAt * 1000,
            ),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row.updatedAt * 1000,
            ),
            deletedAt: row.deletedAt == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(row.deletedAt! * 1000),
          ),
        )
        .toList();
  }

  @override
  Future<CapitalInjection?> getCapitalInjectionById(String id) async {
    final row = await _capitalInjectionsDao.getById(id);
    if (row == null) return null;

    return CapitalInjection(
      id: row.id,
      amount: row.amount,
      currency: row.currency,
      source: row.source,
      referenceNumber: row.referenceNumber,
      notes: row.notes,
      createdBy: row.createdBy,
      injectedAt: DateTime.fromMillisecondsSinceEpoch(row.injectedAt * 1000),
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt * 1000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt * 1000),
      deletedAt: row.deletedAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.deletedAt! * 1000),
    );
  }

  @override
  Future<void> createCapitalInjection(CapitalInjection injection) async {
    await _capitalInjectionsDao.create(
      db.CapitalInjectionsCompanion.insert(
        id: injection.id,
        amount: injection.amount,
        currency: Value(injection.currency),
        source: Value(injection.source),
        referenceNumber: Value(injection.referenceNumber),
        notes: Value(injection.notes),
        createdBy: Value(injection.createdBy),
        injectedAt: injection.injectedAt.millisecondsSinceEpoch ~/ 1000,
        createdAt: injection.createdAt.millisecondsSinceEpoch ~/ 1000,
        updatedAt: injection.updatedAt.millisecondsSinceEpoch ~/ 1000,
        deletedAt: Value(injection.deletedAt!.millisecondsSinceEpoch ~/ 1000),
      ),
    );
  }

  @override
  Future<void> updateCapitalInjection(CapitalInjection injection) async {
    await _capitalInjectionsDao.updateInjection(
      db.CapitalInjectionsCompanion(
        id: Value(injection.id),
        amount: Value(injection.amount),
        currency: Value(injection.currency),
        source: Value(injection.source),
        referenceNumber: Value(injection.referenceNumber),
        notes: Value(injection.notes),
        createdBy: Value(injection.createdBy),
        injectedAt: Value(injection.injectedAt.millisecondsSinceEpoch ~/ 1000),
        createdAt: Value(injection.createdAt.millisecondsSinceEpoch ~/ 1000),
        updatedAt: Value(_now()),
        deletedAt: Value(injection.deletedAt!.millisecondsSinceEpoch ~/ 1000),
      ),
    );
  }

  @override
  Future<void> deleteCapitalInjection(String id) async {
    await _capitalInjectionsDao.softDelete(id: id, deletedAt: _now());
  }

  @override
  Stream<List<CapitalInjection>> watchCapitalInjections() {
    return _capitalInjectionsDao.watchAll().map(
      (rows) => rows
          .map(
            (row) => CapitalInjection(
              id: row.id,
              amount: row.amount,
              currency: row.currency,
              source: row.source,
              referenceNumber: row.referenceNumber,
              notes: row.notes,
              createdBy: row.createdBy,
              injectedAt: DateTime.fromMillisecondsSinceEpoch(
                row.injectedAt * 1000,
              ),
              createdAt: DateTime.fromMillisecondsSinceEpoch(
                row.createdAt * 1000,
              ),
              updatedAt: DateTime.fromMillisecondsSinceEpoch(
                row.updatedAt * 1000,
              ),
              deletedAt: row.deletedAt == null
                  ? null
                  : DateTime.fromMillisecondsSinceEpoch(row.deletedAt! * 1000),
            ),
          )
          .toList(),
    );
  }

  // LIPA FEE RULES

  @override
  Future<List<LipaFeeRule>> getLipaFeeRules() async {
    final rows = await _lipaFeeRulesDao.getAll();
    return rows.map(LipaFeeRuleModel.fromDatabase).toList();
  }

  @override
  Future<List<LipaFeeRule>> getActiveLipaFeeRules() async {
    final rows = await _lipaFeeRulesDao.getActive();
    return rows.map(LipaFeeRuleModel.fromDatabase).toList();
  }

  @override
  Future<LipaFeeRule?> getLipaFeeRuleById(String id) async {
    final row = await _lipaFeeRulesDao.getById(id);
    return row == null ? null : LipaFeeRuleModel.fromDatabase(row);
  }

  @override
  Future<LipaFeeRule?> getLipaFeeRuleByKey(String ruleKey) async {
    final row = await _lipaFeeRulesDao.getByKey(ruleKey);
    return row == null ? null : LipaFeeRuleModel.fromDatabase(row);
  }

  @override
  Future<void> createLipaFeeRule(LipaFeeRule rule) async {
    final model = LipaFeeRuleModel.fromEntity(rule);
    await _lipaFeeRulesDao.create(model.toCompanion());
  }

  @override
  Future<void> updateLipaFeeRule(LipaFeeRule rule) async {
    final model = LipaFeeRuleModel.fromEntity(
      rule.copyWith(updatedAt: DateTime.now()),
    );

    await _lipaFeeRulesDao.updateRule(
      db.LipaFeeRulesCompanion(
        id: Value(model.id),
        ruleKey: Value(model.ruleKey),
        ruleName: Value(model.ruleName),
        configuration: Value(model.configuration),
        serviceCode: Value(model.serviceCode),
        isActive: Value(model.isActive),
        effectiveFrom: Value(
          model.effectiveFrom!.millisecondsSinceEpoch ~/ 1000,
        ),
        effectiveUntil: Value(
          model.effectiveUntil!.millisecondsSinceEpoch ~/ 1000,
        ),
        createdAt: Value(model.createdAt.millisecondsSinceEpoch ~/ 1000),
        updatedAt: Value(model.updatedAt.millisecondsSinceEpoch ~/ 1000),
        deletedAt: Value(model.deletedAt!.millisecondsSinceEpoch ~/ 1000),
      ),
    );
  }

  @override
  Future<void> setLipaFeeRuleActive({
    required String id,
    required bool isActive,
  }) async {
    await _lipaFeeRulesDao.setActive(
      id: id,
      isActive: isActive,
      updatedAt: _now(),
    );
  }

  @override
  Future<void> deleteLipaFeeRule(String id) async {
    await _lipaFeeRulesDao.softDelete(id: id, deletedAt: _now());
  }

  @override
  Stream<List<LipaFeeRule>> watchLipaFeeRules() {
    return _lipaFeeRulesDao.watchAll().map(
      (rows) => rows.map(LipaFeeRuleModel.fromDatabase).toList(),
    );
  }
}
