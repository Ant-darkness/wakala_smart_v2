import 'package:drift/drift.dart';

import 'app_database.dart';

/// Result returned after a database cleanup operation.
class DatabaseCleanupResult {
  const DatabaseCleanupResult({
    required this.cutoffTimestamp,
    required this.deletedTransactions,
    required this.deletedExpenses,
    required this.deletedDebtors,
    required this.deletedDailyRegisters,
    required this.deletedCommissionPayouts,
    required this.deletedAuditLogs,
    required this.deletedNotifications,
    required this.deletedOutboxItems,
  });

  final int cutoffTimestamp;
  final int deletedTransactions;
  final int deletedExpenses;
  final int deletedDebtors;
  final int deletedDailyRegisters;
  final int deletedCommissionPayouts;
  final int deletedAuditLogs;
  final int deletedNotifications;
  final int deletedOutboxItems;

  int get totalDeleted =>
      deletedTransactions +
      deletedExpenses +
      deletedDebtors +
      deletedDailyRegisters +
      deletedCommissionPayouts +
      deletedAuditLogs +
      deletedNotifications +
      deletedOutboxItems;
}

/// Removes old, safely synchronized records.
///
/// Default retention: three calendar months.
///
/// Records still awaiting synchronization, open registers,
/// unsettled debts and unread notifications are preserved.
class DatabaseCleanupService {
  DatabaseCleanupService({required this._database, this.retentionMonths = 3})
    : assert(retentionMonths > 0);

  final AppDatabase _database;
  final int retentionMonths;

  /// Calculates the retention cutoff using calendar months.
  ///
  /// Uses the local device timezone. Configure devices to
  /// Africa/Dar_es_Salaam for the intended business timezone.
  DateTime calculateCutoff([DateTime? reference]) {
    final now = reference ?? DateTime.now();

    final targetMonth = now.month - retentionMonths;

    final targetDate = DateTime(now.year, targetMonth, 1);

    final lastDayOfTargetMonth = DateTime(
      targetDate.year,
      targetDate.month + 1,
      0,
    ).day;

    final day = now.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : now.day;

    return DateTime(
      targetDate.year,
      targetDate.month,
      day,
      now.hour,
      now.minute,
      now.second,
      now.millisecond,
      now.microsecond,
    );
  }

  /// Runs all cleanup operations atomically.
  ///
  /// If any deletion fails, the transaction is rolled back.
  Future<DatabaseCleanupResult> runCleanup({DateTime? referenceTime}) async {
    final cutoff = calculateCutoff(referenceTime);
    final cutoffTimestamp = cutoff.millisecondsSinceEpoch;

    return _database.transaction(() async {
      // Delete only synchronized transactions.
      final deletedTransactions =
          await (_database.delete(_database.transactions)..where(
                (t) =>
                    t.transactionAt.isSmallerThanValue(cutoffTimestamp) &
                    t.deletedAt.isNull() &
                    t.syncStatus.equals('SYNCED'),
              ))
              .go();

      // Delete only synchronized expenses.
      final deletedExpenses =
          await (_database.delete(_database.expenses)..where(
                (t) =>
                    t.expenseAt.isSmallerThanValue(cutoffTimestamp) &
                    t.deletedAt.isNull() &
                    t.syncStatus.equals('SYNCED'),
              ))
              .go();

      // Delete only settled and synchronized debts.
      final deletedDebtors =
          await (_database.delete(_database.debtors)..where(
                (t) =>
                    t.status.equals('SETTLED') &
                    t.settledAt.isSmallerThanValue(cutoffTimestamp) &
                    t.deletedAt.isNull() &
                    t.syncStatus.equals('SYNCED'),
              ))
              .go();

      // Never delete open registers.
      final deletedDailyRegisters =
          await (_database.delete(_database.dailyRegisters)..where(
                (t) =>
                    t.status.equals('CLOSED') &
                    t.closedAt.isSmallerThanValue(cutoffTimestamp) &
                    t.syncStatus.equals('SYNCED'),
              ))
              .go();

      // Delete only paid and synchronized commission payouts.
      final deletedCommissionPayouts =
          await (_database.delete(_database.commissionPayouts)..where(
                (t) =>
                    t.status.equals('PAID') &
                    t.paidAt.isSmallerThanValue(cutoffTimestamp) &
                    t.deletedAt.isNull() &
                    t.syncStatus.equals('SYNCED'),
              ))
              .go();

      // Keep audit records that have not reached the server.
      final deletedAuditLogs =
          await (_database.delete(_database.auditLogs)..where(
                (t) =>
                    t.createdAt.isSmallerThanValue(cutoffTimestamp) &
                    t.syncStatus.equals('SYNCED'),
              ))
              .go();

      // Keep unread and unsynchronized notifications.
      final deletedNotifications =
          await (_database.delete(_database.appNotifications)..where(
                (t) =>
                    t.isRead.equals(true) &
                    t.createdAt.isSmallerThanValue(cutoffTimestamp) &
                    t.syncStatus.equals('SYNCED'),
              ))
              .go();

      // Only acknowledged outbox entries are eligible.
      final deletedOutboxItems =
          await (_database.delete(_database.syncOutbox)..where(
                (t) =>
                    t.status.equals('ACKNOWLEDGED') &
                    t.acknowledgedAt.isSmallerThanValue(cutoffTimestamp),
              ))
              .go();

      return DatabaseCleanupResult(
        cutoffTimestamp: cutoffTimestamp,
        deletedTransactions: deletedTransactions,
        deletedExpenses: deletedExpenses,
        deletedDebtors: deletedDebtors,
        deletedDailyRegisters: deletedDailyRegisters,
        deletedCommissionPayouts: deletedCommissionPayouts,
        deletedAuditLogs: deletedAuditLogs,
        deletedNotifications: deletedNotifications,
        deletedOutboxItems: deletedOutboxItems,
      );
    });
  }
}
