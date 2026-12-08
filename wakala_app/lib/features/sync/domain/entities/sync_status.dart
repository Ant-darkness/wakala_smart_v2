enum SyncStatus {
  idle,
  running,
  success,
  failed,
  pending,
  acknowledged,
  rejected,
  conflict;

  String get value => name.toUpperCase();

  static SyncStatus fromString(String? value) {
    switch (value?.trim().toUpperCase()) {
      case 'RUNNING':
        return SyncStatus.running;
      case 'SUCCESS':
        return SyncStatus.success;
      case 'FAILED':
        return SyncStatus.failed;
      case 'PENDING':
        return SyncStatus.pending;
      case 'ACKNOWLEDGED':
      case 'SYNCED':
        return SyncStatus.acknowledged;
      case 'REJECTED':
        return SyncStatus.rejected;
      case 'CONFLICT':
        return SyncStatus.conflict;
      case 'IDLE':
      default:
        return SyncStatus.idle;
    }
  }

  bool get isTerminal =>
      this == SyncStatus.acknowledged ||
      this == SyncStatus.rejected ||
      this == SyncStatus.conflict;
}
