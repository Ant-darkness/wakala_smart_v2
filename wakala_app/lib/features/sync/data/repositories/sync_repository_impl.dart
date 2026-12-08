import 'dart:math';

import '../../domain/entities/sync_operation.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/sync_local_datasource.dart';
import '../datasources/sync_remote_datasource.dart';
import '../models/sync_batch_result_model.dart';

class SyncRepositoryImpl implements SyncRepository {
  SyncRepositoryImpl({
    required SyncLocalDatasource localDatasource,
    required SyncRemoteDatasource remoteDatasource,
    required this._deviceId,
    Random? random,
  }) : _local = localDatasource,
       _remote = remoteDatasource,
       _random = random ?? Random();

  final SyncLocalDatasource _local;
  final SyncRemoteDatasource _remote;
  final String _deviceId;
  final Random _random;

  bool _isSyncing = false;

  static const int _batchSize = 100;
  static const int _maxPullPages = 20;
  static const int _baseRetrySeconds = 5;
  static const int _maxRetrySeconds = 60 * 60;
  static const int _jitterSeconds = 10;

  @override
  Future<void> synchronize() async {
    if (_isSyncing) return;

    _isSyncing = true;
    await _local.markRunning();

    try {
      await pushPendingOperations();
      await pullRemoteChanges();
      await _local.markSuccessful();
    } catch (error) {
      await _local.markFailed(error.toString());
      rethrow;
    } finally {
      _isSyncing = false;
    }
  }

  @override
  Future<void> pushPendingOperations() async {
    final operations = await _local.getPendingOperations(limit: _batchSize);

    if (operations.isEmpty) return;

    final response = await _remote.pushOperations(
      operations: operations,
      deviceId: _deviceId,
    );

    final resultsById = <String, SyncItemResultModel>{
      for (final result in response.results)
        if (result.id.isNotEmpty) result.id: result,
    };

    for (final operation in operations) {
      final result = resultsById[operation.id];

      if (result == null) {
        await _scheduleRetry(
          operation,
          'Server haikurudisha matokeo ya operation hii.',
        );
        continue;
      }

      switch (result.status) {
        case 'ACKNOWLEDGED':
        case 'ACCEPTED':
        case 'SUCCESS':
        case 'SYNCED':
          await _local.markAcknowledged(operation.id);
          break;

        case 'REJECTED':
        case 'INVALID':
          await _local.markRejected(
            operation.id,
            result.error ?? 'Server imekataa operation hii.',
          );
          break;

        case 'CONFLICT':
          await _local.markConflict(
            operation.id,
            result.error ?? 'Kuna mgongano wa taarifa.',
          );
          break;

        case 'RETRY':
        case 'PENDING':
        case 'FAILED':
        default:
          await _scheduleRetry(
            operation,
            result.error ?? 'Operation haijakamilika.',
          );
      }
    }

    await _local.markPushSuccessful();
  }

  @override
  Future<void> pullRemoteChanges() async {
    var cursor = await _local.getPullCursor();

    for (var page = 0; page < _maxPullPages; page++) {
      final response = await _remote.pullChanges(
        deviceId: _deviceId,
        cursor: cursor,
        limit: _batchSize,
      );

      await _local.applyRemoteChanges(response.items);

      cursor = response.nextCursor;

      await _local.markPullSuccessful(
        cursor: cursor,
        serverVersion: response.serverVersion,
      );

      if (!response.hasMore || response.items.isEmpty) {
        break;
      }
    }
  }

  Future<void> _scheduleRetry(SyncOperation operation, String error) async {
    final exponent = min(operation.attempts, 10);
    final exponentialSeconds = min(
      _baseRetrySeconds * (1 << exponent),
      _maxRetrySeconds,
    );
    final jitter = _random.nextInt(_jitterSeconds + 1);

    final retryAt = DateTime.now()
        .add(Duration(seconds: exponentialSeconds + jitter))
        .millisecondsSinceEpoch;

    await _local.scheduleRetry(
      operation.id,
      nextRetryAt: retryAt,
      error: error,
    );
  }

  @override
  Future<int> getPendingCount() {
    return _local.getPendingCount();
  }

  @override
  Stream<int> watchPendingCount() {
    return _local.watchPendingCount();
  }

  @override
  Future<SyncStatus> getSyncStatus() {
    return _local.getSyncStatus();
  }

  @override
  Stream<SyncStatus> watchSyncStatus() {
    return _local.watchSyncStatus();
  }

  @override
  Future<DateTime?> getLastSuccessfulSync() {
    return _local.getLastSuccessfulSync();
  }

  @override
  Future<String?> getLastSyncError() {
    return _local.getLastSyncError();
  }
}
