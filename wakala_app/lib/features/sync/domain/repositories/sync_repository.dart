import '../entities/sync_status.dart';

abstract class SyncRepository {
  Future<void> synchronize();

  Future<void> pushPendingOperations();

  Future<void> pullRemoteChanges();

  Future<int> getPendingCount();

  Stream<int> watchPendingCount();

  Future<SyncStatus> getSyncStatus();

  Stream<SyncStatus> watchSyncStatus();

  Future<DateTime?> getLastSuccessfulSync();

  Future<String?> getLastSyncError();
}
