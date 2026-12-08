import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/sync_outbox_dao.dart';
import '../../../../core/database/daos/transactions_dao.dart';

class TransactionOutboxLocalDatasource {
  TransactionOutboxLocalDatasource({
    required this._database,
    required this._transactionsDao,
    required this._syncOutboxDao,
  });

  final AppDatabase _database;
  final TransactionsDao _transactionsDao;
  final SyncOutboxDao _syncOutboxDao;

  Future<void> createTransactionWithOutbox({
    required TransactionsCompanion transaction,
    required SyncOutboxCompanion outboxItem,
  }) async {
    await _database.transaction(() async {
      await _transactionsDao.create(transaction);
      await _syncOutboxDao.insertItem(outboxItem);
    });
  }

  Future<void> updateTransactionWithOutbox({
    required TransactionsCompanion transaction,
    required SyncOutboxCompanion outboxItem,
  }) async {
    await _database.transaction(() async {
      final updatedRows = await _transactionsDao.updateTransaction(transaction);

      if (updatedRows == 0) {
        throw StateError(
          'Transaction does not exist or has already been deleted.',
        );
      }

      await _syncOutboxDao.insertItem(outboxItem);
    });
  }

  /// Soft-delete na outbox vinaandikwa ndani ya database transaction moja.
  Future<void> deleteTransactionWithOutbox({
    required String id,
    required int deletedAt,
    required SyncOutboxCompanion outboxItem,
  }) async {
    await _database.transaction(() async {
      final deletedRows = await _transactionsDao.softDelete(
        id: id,
        deletedAt: deletedAt,
      );

      if (deletedRows == 0) {
        throw StateError(
          'Transaction does not exist or has already been deleted.',
        );
      }

      await _syncOutboxDao.insertItem(outboxItem);
    });
  }

  Future<List<SyncOutboxData>> getPendingOutboxItems({int limit = 100}) {
    return _syncOutboxDao.getPending(limit: limit);
  }

  Future<int> getPendingOutboxCount() {
    return _syncOutboxDao.getPendingCount();
  }
}
