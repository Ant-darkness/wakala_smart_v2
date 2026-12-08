import 'dart:convert';

//import 'package:drift/drift.dart' as drift;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/sync_outbox_dao.dart';
import '../../../../core/database/daos/transactions_dao.dart';
import '../../domain/entities/transaction.dart' as domain;
import '../../domain/entities/transaction_sync_summary.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../datasources/transaction_outbox_local_datasource.dart';
import '../datasources/transactions_remote_datasource.dart';
import '../models/transaction_model.dart';

class TransactionsRepositoryImpl implements TransactionsRepository {
  TransactionsRepositoryImpl({
    required this._transactionsDao,
    required this._syncOutboxDao,
    required this._outboxDatasource,
    required this._remoteDatasource,
  });

  final TransactionsDao _transactionsDao;
  final SyncOutboxDao _syncOutboxDao;
  final TransactionOutboxLocalDatasource _outboxDatasource;
  final TransactionsRemoteDatasource _remoteDatasource;

  @override
  Future<List<domain.Transaction>> getTransactions({
    int limit = 100,
    int offset = 0,
  }) async {
    final records = await _transactionsDao.getAll(limit: limit, offset: offset);

    return records.map(TransactionModel.fromDatabase).toList();
  }

  @override
  Stream<List<domain.Transaction>> watchTransactions() {
    return _transactionsDao.watchAll().map(
      (records) => records.map(TransactionModel.fromDatabase).toList(),
    );
  }

  @override
  Future<domain.Transaction?> getTransactionById(String id) async {
    final record = await _transactionsDao.getById(id);

    if (record == null) {
      return null;
    }

    return TransactionModel.fromDatabase(record);
  }

  @override
  Future<List<domain.Transaction>> getTransactionsByAccount(
    String accountId,
  ) async {
    final records = await _transactionsDao.getByAccount(accountId);

    return records.map(TransactionModel.fromDatabase).toList();
  }

  @override
  Future<List<domain.Transaction>> getTransactionsByType(String type) async {
    final records = await _transactionsDao.getByType(type);

    return records.map(TransactionModel.fromDatabase).toList();
  }

  @override
  Future<List<domain.Transaction>> searchTransactions({
    String? query,
    String? type,
    String? accountId,
    DateTime? startAt,
    DateTime? endAt,
    int limit = 100,
  }) async {
    final records = await _transactionsDao.search(
      query: query,
      type: type,
      accountId: accountId,
      startAt: _toUnixSeconds(startAt),
      endAt: _toUnixSeconds(endAt),
      limit: limit,
    );

    return records.map(TransactionModel.fromDatabase).toList();
  }

  @override
  Future<void> createTransaction(domain.Transaction transaction) async {
    final model = TransactionModel.fromEntity(transaction);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final outboxItem = SyncOutboxCompanion.insert(
      id: _createOutboxId(transaction.id),
      entityType: 'transaction',
      entityId: transaction.id,
      operation: 'CREATE',
      payload: jsonEncode(model.toJson()),
      createdAt: now,
      updatedAt: now,
    );

    await _outboxDatasource.createTransactionWithOutbox(
      transaction: model.toCompanion(),
      outboxItem: outboxItem,
    );
  }

  @override
  Future<void> updateTransaction(domain.Transaction transaction) async {
    final model = TransactionModel.fromEntity(transaction);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final outboxItem = SyncOutboxCompanion.insert(
      id: _createOutboxId(transaction.id),
      entityType: 'transaction',
      entityId: transaction.id,
      operation: 'UPDATE',
      payload: jsonEncode(model.toJson()),
      createdAt: now,
      updatedAt: now,
    );

    await _outboxDatasource.updateTransactionWithOutbox(
      transaction: model.toUpdateCompanion(),
      outboxItem: outboxItem,
    );
  }

  @override
  Future<void> deleteTransaction(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final outboxItem = SyncOutboxCompanion.insert(
      id: _createOutboxId(id),
      entityType: 'transaction',
      entityId: id,
      operation: 'DELETE',
      payload: jsonEncode({'id': id, 'deleted_at': now}),
      createdAt: now,
      updatedAt: now,
    );

    await _outboxDatasource.deleteTransactionWithOutbox(
      id: id,
      deletedAt: now,
      outboxItem: outboxItem,
    );
  }

  @override
  Future<TransactionSyncSummary> getSyncSummary() async {
    final pending = await _syncOutboxDao.getByStatus('PENDING');
    final acknowledged = await _syncOutboxDao.getByStatus('ACKNOWLEDGED');
    final rejected = await _syncOutboxDao.getByStatus('REJECTED');
    final conflicts = await _syncOutboxDao.getByStatus('CONFLICT');

    return TransactionSyncSummary(
      pending: pending.length,
      acknowledged: acknowledged.length,
      rejected: rejected.length,
      conflicts: conflicts.length,
    );
  }

  Future<List<domain.Transaction>> fetchRemoteTransactions({
    bool forceRefresh = false,
  }) async {
    final records = await _remoteDatasource.getTransactions(
      forceRefresh: forceRefresh,
    );

    return List<domain.Transaction>.from(records);
  }

  int? _toUnixSeconds(DateTime? dateTime) {
    if (dateTime == null) {
      return null;
    }

    return dateTime.millisecondsSinceEpoch ~/ 1000;
  }

  String _createOutboxId(String transactionId) {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    return 'transaction-$transactionId-$timestamp';
  }
}
