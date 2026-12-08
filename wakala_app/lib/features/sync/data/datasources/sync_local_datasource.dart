import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/sync_outbox_dao.dart';
import '../../domain/entities/sync_operation.dart';
import '../../domain/entities/sync_status.dart';

class SyncLocalDatasource {
  SyncLocalDatasource({required this._database, required this._outboxDao});

  final AppDatabase _database;
  final SyncOutboxDao _outboxDao;

  static const String _syncStateId = 'main';

  Future<List<SyncOperation>> getPendingOperations({int limit = 100}) async {
    final rows = await _outboxDao.getPending(limit: limit);

    return rows.map((row) {
      final decoded = jsonDecode(row.payload);
      final payload = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};

      return SyncOperation(
        id: row.id,
        entityType: row.entityType,
        entityId: row.entityId,
        operation: row.operation,
        payload: payload,
        status: SyncStatus.fromString(row.status),
        attempts: row.attempts,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        nextRetryAt: row.nextRetryAt,
        lastError: row.lastError,
      );
    }).toList();
  }

  Future<int> getPendingCount() {
    return _outboxDao.getPendingCount();
  }

  Stream<int> watchPendingCount() {
    return _outboxDao.watchPending().map((items) => items.length);
  }

  Future<void> markAcknowledged(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _outboxDao.markAsAcknowledged(id, now);
  }

  Future<void> markRejected(String id, String error) async {
    await _outboxDao.markAsRejected(id, error);
  }

  Future<void> markConflict(String id, String error) async {
    await _outboxDao.markAsConflict(id, error);
  }

  Future<void> scheduleRetry(
    String id, {
    required int nextRetryAt,
    required String error,
  }) {
    return _outboxDao.scheduleRetry(id, nextRetryAt: nextRetryAt, error: error);
  }

  Future<String?> getPullCursor() async {
    final state = await _getSyncState();
    return state?.pullCursor;
  }

  Future<String?> getDeviceId() async {
    final state = await _getSyncState();
    return state?.deviceId;
  }

  Future<void> saveDeviceId(String deviceId) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await _writeSyncState(
      LocalSyncStateTableCompanion(
        deviceId: Value(deviceId),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> markRunning() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await _writeSyncState(
      LocalSyncStateTableCompanion(
        status: const Value('RUNNING'),
        lastSyncAt: Value(now),
        lastError: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> markPushSuccessful() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await _writeSyncState(
      LocalSyncStateTableCompanion(
        lastSuccessfulPushAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> markPullSuccessful({
    String? cursor,
    String? serverVersion,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await _writeSyncState(
      LocalSyncStateTableCompanion(
        pullCursor: Value(cursor),
        serverVersion: Value(serverVersion),
        lastSuccessfulPullAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> markSuccessful() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await _writeSyncState(
      LocalSyncStateTableCompanion(
        status: const Value('SUCCESS'),
        lastSuccessfulSyncAt: Value(now),
        failureCount: const Value(0),
        lastError: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> markFailed(String error) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final current = await _getSyncState();

    await _writeSyncState(
      LocalSyncStateTableCompanion(
        status: const Value('FAILED'),
        failureCount: Value((current?.failureCount ?? 0) + 1),
        lastError: Value(error),
        updatedAt: Value(now),
      ),
    );
  }

  Future<SyncStatus> getSyncStatus() async {
    final state = await _getSyncState();
    return SyncStatus.fromString(state?.status);
  }

  Stream<SyncStatus> watchSyncStatus() {
    final query = _database.select(_database.localSyncStateTable)
      ..where((table) => table.id.equals(_syncStateId));

    return query.watchSingleOrNull().map(
      (state) => SyncStatus.fromString(state?.status),
    );
  }

  Future<DateTime?> getLastSuccessfulSync() async {
    final state = await _getSyncState();
    final timestamp = state?.lastSuccessfulSyncAt;

    if (timestamp == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  Future<String?> getLastSyncError() async {
    final state = await _getSyncState();
    return state?.lastError;
  }

  Future<void> applyRemoteChanges(List<Map<String, dynamic>> changes) async {
    if (changes.isEmpty) return;

    await _database.transaction(() async {
      for (final change in changes) {
        await _applyRemoteChange(change);
      }
    });
  }

  Future<void> _applyRemoteChange(Map<String, dynamic> change) async {
    final entityType = (change['entity_type'] ?? '').toString().toLowerCase();

    final operation = (change['operation'] ?? 'UPSERT')
        .toString()
        .toUpperCase();

    final rawPayload = change['payload'];
    final payload = rawPayload is Map
        ? Map<String, dynamic>.from(rawPayload)
        : Map<String, dynamic>.from(change);

    final id = (change['entity_id'] ?? payload['id'] ?? '').toString();

    if (id.isEmpty) {
      throw const FormatException(
        'Remote sync item haina entity_id au payload.id.',
      );
    }

    if (operation == 'DELETE') {
      await _deleteRemoteEntity(entityType, id);
      return;
    }

    final now = DateTime.now().millisecondsSinceEpoch;

    switch (entityType) {
      case 'user':
      case 'users':
        await _database
            .into(_database.users)
            .insertOnConflictUpdate(
              UsersCompanion(
                id: Value(id),
                fullName: Value(_string(payload, 'fullName')),
                username: Value(_nullableString(payload, 'username')),
                phoneNumber: Value(_nullableString(payload, 'phoneNumber')),
                email: Value(_nullableString(payload, 'email')),
                passwordHash: Value(_nullableString(payload, 'passwordHash')),
                pinHash: Value(_nullableString(payload, 'pinHash')),
                role: Value(_string(payload, 'role', fallback: 'CASHIER')),
                status: Value(_string(payload, 'status', fallback: 'ACTIVE')),
                isActive: Value(_boolean(payload, 'isActive', fallback: true)),
                lastLoginAt: Value(_integerOrNull(payload, 'lastLoginAt')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                deletedAt: Value(_integerOrNull(payload, 'deletedAt')),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'account':
      case 'accounts':
        await _database
            .into(_database.accounts)
            .insertOnConflictUpdate(
              AccountsCompanion(
                id: Value(id),
                name: Value(_string(payload, 'name')),
                accountType: Value(
                  _string(payload, 'accountType', fallback: 'CASH'),
                ),
                currency: Value(_string(payload, 'currency', fallback: 'TZS')),
                openingBalance: Value(
                  _string(payload, 'openingBalance', fallback: '0'),
                ),
                currentBalance: Value(
                  _string(payload, 'currentBalance', fallback: '0'),
                ),
                description: Value(_nullableString(payload, 'description')),
                isActive: Value(_boolean(payload, 'isActive', fallback: true)),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                deletedAt: Value(_integerOrNull(payload, 'deletedAt')),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'transaction':
      case 'transactions':
        await _database
            .into(_database.transactions)
            .insertOnConflictUpdate(
              TransactionsCompanion(
                id: Value(id),
                accountId: Value(_string(payload, 'accountId')),
                transactionType: Value(
                  _string(payload, 'transactionType', fallback: 'INCOME'),
                ),
                category: Value(_string(payload, 'category')),
                amount: Value(_string(payload, 'amount')),
                currency: Value(_string(payload, 'currency', fallback: 'TZS')),
                description: Value(_nullableString(payload, 'description')),
                referenceNumber: Value(
                  _nullableString(payload, 'referenceNumber'),
                ),
                counterpartyName: Value(
                  _nullableString(payload, 'counterpartyName'),
                ),
                counterpartyPhone: Value(
                  _nullableString(payload, 'counterpartyPhone'),
                ),
                transactionAt: Value(_integer(payload, 'transactionAt')),
                status: Value(
                  _string(payload, 'status', fallback: 'COMPLETED'),
                ),
                createdBy: Value(_nullableString(payload, 'createdBy')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                deletedAt: Value(_integerOrNull(payload, 'deletedAt')),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'expense':
      case 'expenses':
        await _database
            .into(_database.expenses)
            .insertOnConflictUpdate(
              ExpensesCompanion(
                id: Value(id),
                accountId: Value(_nullableString(payload, 'accountId')),
                category: Value(_string(payload, 'category')),
                amount: Value(_string(payload, 'amount')),
                currency: Value(_string(payload, 'currency', fallback: 'TZS')),
                description: Value(_nullableString(payload, 'description')),
                paidTo: Value(_nullableString(payload, 'paidTo')),
                receiptPath: Value(_nullableString(payload, 'receiptPath')),
                expenseAt: Value(_integer(payload, 'expenseAt')),
                createdBy: Value(_nullableString(payload, 'createdBy')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                deletedAt: Value(_integerOrNull(payload, 'deletedAt')),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'debtor':
      case 'debtors':
        await _database
            .into(_database.debtors)
            .insertOnConflictUpdate(
              DebtorsCompanion(
                id: Value(id),
                customerName: Value(_string(payload, 'customerName')),
                customerPhone: Value(_nullableString(payload, 'customerPhone')),
                totalAmount: Value(_string(payload, 'totalAmount')),
                paidAmount: Value(
                  _string(payload, 'paidAmount', fallback: '0'),
                ),
                balanceAmount: Value(_string(payload, 'balanceAmount')),
                dueDate: Value(_integerOrNull(payload, 'dueDate')),
                status: Value(
                  _string(payload, 'status', fallback: 'UNSETTLED'),
                ),
                notes: Value(_nullableString(payload, 'notes')),
                createdBy: Value(_nullableString(payload, 'createdBy')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                settledAt: Value(_integerOrNull(payload, 'settledAt')),
                deletedAt: Value(_integerOrNull(payload, 'deletedAt')),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'operational_line':
      case 'operational_lines':
        await _database
            .into(_database.operationalLines)
            .insertOnConflictUpdate(
              OperationalLinesCompanion(
                id: Value(id),
                name: Value(_string(payload, 'name')),
                code: Value(_nullableString(payload, 'code')),
                description: Value(_nullableString(payload, 'description')),
                commissionRate: Value(
                  _string(payload, 'commissionRate', fallback: '0'),
                ),
                status: Value(_string(payload, 'status', fallback: 'ACTIVE')),
                isActive: Value(_boolean(payload, 'isActive', fallback: true)),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                deletedAt: Value(_integerOrNull(payload, 'deletedAt')),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'daily_register':
      case 'daily_registers':
        await _database
            .into(_database.dailyRegisters)
            .insertOnConflictUpdate(
              DailyRegistersCompanion(
                id: Value(id),
                registerDate: Value(_string(payload, 'registerDate')),
                openingBalance: Value(
                  _string(payload, 'openingBalance', fallback: '0'),
                ),
                closingBalance: Value(
                  _nullableString(payload, 'closingBalance'),
                ),
                expectedBalance: Value(
                  _nullableString(payload, 'expectedBalance'),
                ),
                actualBalance: Value(_nullableString(payload, 'actualBalance')),
                variance: Value(_nullableString(payload, 'variance')),
                status: Value(_string(payload, 'status', fallback: 'OPEN')),
                openedBy: Value(_nullableString(payload, 'openedBy')),
                closedBy: Value(_nullableString(payload, 'closedBy')),
                openedAt: Value(_integer(payload, 'openedAt', fallback: now)),
                closedAt: Value(_integerOrNull(payload, 'closedAt')),
                notes: Value(_nullableString(payload, 'notes')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'commission_payout':
      case 'commission_payouts':
        await _database
            .into(_database.commissionPayouts)
            .insertOnConflictUpdate(
              CommissionPayoutsCompanion(
                id: Value(id),
                userId: Value(_nullableString(payload, 'userId')),
                operationalLineId: Value(
                  _nullableString(payload, 'operationalLineId'),
                ),
                amount: Value(_string(payload, 'amount')),
                currency: Value(_string(payload, 'currency', fallback: 'TZS')),
                status: Value(_string(payload, 'status', fallback: 'PENDING')),
                referenceNumber: Value(
                  _nullableString(payload, 'referenceNumber'),
                ),
                notes: Value(_nullableString(payload, 'notes')),
                paidAt: Value(_integerOrNull(payload, 'paidAt')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                deletedAt: Value(_integerOrNull(payload, 'deletedAt')),
                syncStatus: const Value('SYNCED'),
                syncVersion: Value(
                  _integer(payload, 'syncVersion', fallback: 1),
                ),
              ),
            );

      case 'audit_log':
      case 'audit_logs':
        await _database
            .into(_database.auditLogs)
            .insertOnConflictUpdate(
              AuditLogsCompanion(
                id: Value(id),
                actorUserId: Value(_nullableString(payload, 'actorUserId')),
                action: Value(_string(payload, 'action')),
                entityType: Value(_nullableString(payload, 'entityType')),
                entityId: Value(_nullableString(payload, 'entityId')),
                oldValue: Value(_nullableString(payload, 'oldValue')),
                newValue: Value(_nullableString(payload, 'newValue')),
                ipAddress: Value(_nullableString(payload, 'ipAddress')),
                deviceId: Value(_nullableString(payload, 'deviceId')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                syncStatus: const Value('SYNCED'),
              ),
            );

      case 'notification':
      case 'notifications':
      case 'app_notifications':
        await _database
            .into(_database.appNotifications)
            .insertOnConflictUpdate(
              AppNotificationsCompanion(
                id: Value(id),
                title: Value(_string(payload, 'title')),
                body: Value(_string(payload, 'body')),
                notificationType: Value(
                  _string(payload, 'notificationType', fallback: 'GENERAL'),
                ),
                isRead: Value(_boolean(payload, 'isRead', fallback: false)),
                readAt: Value(_integerOrNull(payload, 'readAt')),
                payload: Value(_nullableString(payload, 'payload')),
                createdAt: Value(_integer(payload, 'createdAt', fallback: now)),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
                syncStatus: const Value('SYNCED'),
              ),
            );

      case 'app_setting':
      case 'app_settings':
        await _database
            .into(_database.appSettings)
            .insertOnConflictUpdate(
              AppSettingsCompanion(
                id: Value(id),
                settingKey: Value(_string(payload, 'settingKey')),
                settingValue: Value(_string(payload, 'settingValue')),
                description: Value(_nullableString(payload, 'description')),
                updatedAt: Value(_integer(payload, 'updatedAt', fallback: now)),
              ),
            );

      default:
        throw FormatException(
          'Aina ya taarifa ya sync haitambuliki: $entityType',
        );
    }
  }

  Future<void> _deleteRemoteEntity(String entityType, String id) async {
    switch (entityType) {
      case 'user':
      case 'users':
        await (_database.delete(
          _database.users,
        )..where((table) => table.id.equals(id))).go();
      case 'account':
      case 'accounts':
        await (_database.delete(
          _database.accounts,
        )..where((table) => table.id.equals(id))).go();
      case 'transaction':
      case 'transactions':
        await (_database.delete(
          _database.transactions,
        )..where((table) => table.id.equals(id))).go();
      case 'expense':
      case 'expenses':
        await (_database.delete(
          _database.expenses,
        )..where((table) => table.id.equals(id))).go();
      case 'debtor':
      case 'debtors':
        await (_database.delete(
          _database.debtors,
        )..where((table) => table.id.equals(id))).go();
      case 'operational_line':
      case 'operational_lines':
        await (_database.delete(
          _database.operationalLines,
        )..where((table) => table.id.equals(id))).go();
      case 'daily_register':
      case 'daily_registers':
        await (_database.delete(
          _database.dailyRegisters,
        )..where((table) => table.id.equals(id))).go();
      case 'commission_payout':
      case 'commission_payouts':
        await (_database.delete(
          _database.commissionPayouts,
        )..where((table) => table.id.equals(id))).go();
      case 'audit_log':
      case 'audit_logs':
        await (_database.delete(
          _database.auditLogs,
        )..where((table) => table.id.equals(id))).go();
      case 'notification':
      case 'notifications':
      case 'app_notifications':
        await (_database.delete(
          _database.appNotifications,
        )..where((table) => table.id.equals(id))).go();
      case 'app_setting':
      case 'app_settings':
        await (_database.delete(
          _database.appSettings,
        )..where((table) => table.id.equals(id))).go();
      default:
        throw FormatException('Haiwezekani kufuta entity type: $entityType');
    }
  }

  Future<LocalSyncStateTableData?> _getSyncState() {
    final query = _database.select(_database.localSyncStateTable)
      ..where((table) => table.id.equals(_syncStateId));

    return query.getSingleOrNull();
  }

  Future<void> _writeSyncState(LocalSyncStateTableCompanion changes) async {
    await _database.transaction(() async {
      final current = await _getSyncState();
      final now = DateTime.now().millisecondsSinceEpoch;

      if (current == null) {
        await _database
            .into(_database.localSyncStateTable)
            .insert(
              LocalSyncStateTableCompanion.insert(
                id: _syncStateId,
                createdAt: now,
                updatedAt: now,
                status: changes.status.present
                    ? changes.status
                    : const Value('IDLE'),
                pullCursor: changes.pullCursor,
                lastSyncAt: changes.lastSyncAt,
                lastSuccessfulSyncAt: changes.lastSuccessfulSyncAt,
                lastSuccessfulPushAt: changes.lastSuccessfulPushAt,
                lastSuccessfulPullAt: changes.lastSuccessfulPullAt,
                failureCount: changes.failureCount,
                lastError: changes.lastError,
                deviceId: changes.deviceId,
                serverVersion: changes.serverVersion,
              ),
            );
      } else {
        await (_database.update(_database.localSyncStateTable)
              ..where((table) => table.id.equals(_syncStateId)))
            .write(changes.copyWith(updatedAt: Value(now)));
      }
    });
  }

  static String _string(
    Map<String, dynamic> map,
    String key, {
    String fallback = '',
  }) {
    final value = map[key];
    return value == null ? fallback : value.toString();
  }

  static String? _nullableString(Map<String, dynamic> map, String key) {
    final value = map[key];
    return value?.toString();
  }

  static int _integer(
    Map<String, dynamic> map,
    String key, {
    int fallback = 0,
  }) {
    final value = map[key];
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static int? _integerOrNull(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static bool _boolean(
    Map<String, dynamic> map,
    String key, {
    bool fallback = false,
  }) {
    final value = map[key];
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return fallback;
  }
}
