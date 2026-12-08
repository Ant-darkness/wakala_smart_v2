//import 'package:drift/drift.dart' as drift;

import '../../../../core/database/daos/debtors_dao.dart';
import '../../domain/entities/debtor.dart';
import '../../domain/repositories/debts_repository.dart';
import '../datasources/debts_remote_datasource.dart';
import '../models/debt_model.dart';

class DebtsRepositoryImpl implements DebtsRepository {
  DebtsRepositoryImpl({
    required this._debtorsDao,
    required this._remoteDatasource,
  });

  final DebtorsDao _debtorsDao;
  final DebtsRemoteDatasource _remoteDatasource;

  @override
  Future<List<Debtor>> getDebtors({int limit = 100, int offset = 0}) async {
    final records = await _debtorsDao.getAll(limit: limit, offset: offset);

    return records.map(DebtModel.fromDatabase).toList();
  }

  @override
  Stream<List<Debtor>> watchDebtors() {
    return _debtorsDao.watchAll().map(
      (records) => records.map(DebtModel.fromDatabase).toList(),
    );
  }

  @override
  Future<Debtor?> getDebtorById(String id) async {
    final record = await _debtorsDao.getById(id);

    if (record == null) return null;

    return DebtModel.fromDatabase(record);
  }

  @override
  Future<List<Debtor>> getUnsettledDebtors() async {
    final records = await _debtorsDao.getUnsettled();

    return records.map(DebtModel.fromDatabase).toList();
  }

  @override
  Future<List<Debtor>> getOverdueDebtors() async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final records = await _debtorsDao.getOverdue(now);

    return records.map(DebtModel.fromDatabase).toList();
  }

  @override
  Future<List<Debtor>> searchDebtors(String query) async {
    final normalizedQuery = query.trim();

    if (normalizedQuery.isEmpty) {
      return [];
    }

    final records = await _debtorsDao.searchByName(normalizedQuery);

    return records.map(DebtModel.fromDatabase).toList();
  }

  @override
  Future<void> createDebtor(Debtor debtor) async {
    final model = DebtModel.fromEntity(debtor);

    await _debtorsDao.create(model.toCompanion());
  }

  @override
  Future<void> updateDebtor(Debtor debtor) async {
    final model = DebtModel.fromEntity(debtor);

    final updatedRows = await _debtorsDao.updateDebtor(
      model.toUpdateCompanion(),
    );

    if (updatedRows == 0) {
      throw StateError('Debtor does not exist or has already been deleted.');
    }
  }

  @override
  Future<void> recordPayment({
    required String debtorId,
    required String paidAmount,
    required String balanceAmount,
    required bool settled,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final updatedRows = await _debtorsDao.recordPayment(
      id: debtorId,
      paidAmount: paidAmount,
      balanceAmount: balanceAmount,
      updatedAt: now,
      settled: settled,
    );

    if (updatedRows == 0) {
      throw StateError(
        'Payment could not be recorded. Debtor may be missing or settled.',
      );
    }
  }

  @override
  Future<void> deleteDebtor(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final deletedRows = await _debtorsDao.softDelete(id: id, deletedAt: now);

    if (deletedRows == 0) {
      throw StateError('Only an existing settled debtor can be deleted.');
    }
  }

  @override
  Future<int> countUnsettledDebtors() {
    return _debtorsDao.countUnsettled();
  }

  @override
  Future<int> countOverdueDebtors() {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    return _debtorsDao.countOverdue(now);
  }

  Future<List<Debtor>> fetchRemoteDebtors({bool forceRefresh = false}) async {
    final records = await _remoteDatasource.getDebtors(
      forceRefresh: forceRefresh,
    );

    return List<Debtor>.from(records);
  }
}
