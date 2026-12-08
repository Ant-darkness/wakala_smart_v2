class TransactionSyncSummary {
  const TransactionSyncSummary({
    this.pending = 0,
    this.acknowledged = 0,
    this.rejected = 0,
    this.conflicts = 0,
  });

  final int pending;
  final int acknowledged;
  final int rejected;
  final int conflicts;

  int get total => pending + acknowledged + rejected + conflicts;

  bool get hasPending => pending > 0;

  bool get hasFailures => rejected > 0 || conflicts > 0;

  TransactionSyncSummary copyWith({
    int? pending,
    int? acknowledged,
    int? rejected,
    int? conflicts,
  }) {
    return TransactionSyncSummary(
      pending: pending ?? this.pending,
      acknowledged: acknowledged ?? this.acknowledged,
      rejected: rejected ?? this.rejected,
      conflicts: conflicts ?? this.conflicts,
    );
  }

  @override
  String toString() {
    return 'TransactionSyncSummary('
        'pending: $pending, '
        'acknowledged: $acknowledged, '
        'rejected: $rejected, '
        'conflicts: $conflicts'
        ')';
  }
}
