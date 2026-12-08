import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/accounts_dao.dart';
import 'daos/audit_logs_dao.dart';
import 'daos/capital_injections_dao.dart';
import 'daos/capital_movements_dao.dart';
import 'daos/commission_payouts_dao.dart';
import 'daos/daily_registers_dao.dart';
import 'daos/debtors_dao.dart';
import 'daos/expenses_dao.dart';
import 'daos/lipa_fee_rules_dao.dart';
import 'daos/master_capitals_dao.dart';
import 'daos/notifications_dao.dart';
import 'daos/operational_lines_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/sync_outbox_dao.dart';
import 'daos/transactions_dao.dart';
import 'daos/users_dao.dart';

import 'tables/local_cache_tables.dart';
import 'tables/local_sync_state_table.dart';
import 'tables/local_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Accounts,
    Transactions,
    Expenses,
    Debtors,
    OperationalLines,
    DailyRegisters,
    CommissionPayouts,
    AuditLogs,
    AppNotifications,
    AppSettings,
    SyncOutbox,
    LocalCacheTables,
    LocalSyncStateTable,
    MasterCapitals,
    CapitalMovements,
    CapitalInjections,
    LipaFeeRules,
  ],
  daos: [
    AccountsDao,
    AuditLogsDao,
    CapitalInjectionsDao,
    CapitalMovementsDao,
    CommissionPayoutsDao,
    DailyRegistersDao,
    DebtorsDao,
    ExpensesDao,
    LipaFeeRulesDao,
    MasterCapitalsDao,
    NotificationsDao,
    OperationalLinesDao,
    SettingsDao,
    SyncOutboxDao,
    TransactionsDao,
    UsersDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? executor})
    : super(executor ?? driftDatabase(name: 'wakala_smart'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await migrator.createTable(masterCapitals);
        await migrator.createTable(capitalMovements);
        await migrator.createTable(capitalInjections);
        await migrator.createTable(lipaFeeRules);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
      await customStatement('PRAGMA journal_mode = WAL;');
      await customStatement('PRAGMA busy_timeout = 5000;');
    },
  );
}
