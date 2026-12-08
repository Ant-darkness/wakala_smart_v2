import 'package:drift/drift.dart';

/// ===============================================================
/// USERS
/// ===============================================================

class Users extends Table {
  TextColumn get id => text()();

  TextColumn get fullName => text()();

  TextColumn get username => text().nullable()();

  TextColumn get phoneNumber => text().nullable()();

  TextColumn get email => text().nullable()();

  TextColumn get passwordHash => text().nullable()();

  TextColumn get pinHash => text().nullable()();

  TextColumn get role => text().withDefault(const Constant('CASHIER'))();

  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  IntColumn get lastLoginAt => integer().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// ACCOUNTS
/// ===============================================================

class Accounts extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get accountType => text().withDefault(const Constant('CASH'))();

  TextColumn get currency => text().withDefault(const Constant('TZS'))();

  /// Monetary values are stored as decimal strings to avoid
  /// floating-point precision errors.
  TextColumn get openingBalance => text().withDefault(const Constant('0'))();

  TextColumn get currentBalance => text().withDefault(const Constant('0'))();

  TextColumn get description => text().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// TRANSACTIONS
/// ===============================================================

class Transactions extends Table {
  TextColumn get id => text()();

  TextColumn get accountId => text()();

  TextColumn get transactionType =>
      text().withDefault(const Constant('INCOME'))();

  TextColumn get category => text()();

  TextColumn get amount => text()();

  TextColumn get currency => text().withDefault(const Constant('TZS'))();

  TextColumn get description => text().nullable()();

  TextColumn get referenceNumber => text().nullable()();

  TextColumn get counterpartyName => text().nullable()();

  TextColumn get counterpartyPhone => text().nullable()();

  IntColumn get transactionAt => integer()();

  TextColumn get status => text().withDefault(const Constant('COMPLETED'))();

  TextColumn get createdBy => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// EXPENSES
/// ===============================================================

class Expenses extends Table {
  TextColumn get id => text()();

  TextColumn get accountId => text().nullable()();

  TextColumn get category => text()();

  TextColumn get amount => text()();

  TextColumn get currency => text().withDefault(const Constant('TZS'))();

  TextColumn get description => text().nullable()();

  TextColumn get paidTo => text().nullable()();

  TextColumn get receiptPath => text().nullable()();

  IntColumn get expenseAt => integer()();

  TextColumn get createdBy => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// DEBTORS
/// ===============================================================

class Debtors extends Table {
  TextColumn get id => text()();

  TextColumn get customerName => text()();

  TextColumn get customerPhone => text().nullable()();

  TextColumn get totalAmount => text()();

  TextColumn get paidAmount => text().withDefault(const Constant('0'))();

  TextColumn get balanceAmount => text()();

  IntColumn get dueDate => integer().nullable()();

  TextColumn get status => text().withDefault(const Constant('UNSETTLED'))();

  TextColumn get notes => text().nullable()();

  TextColumn get createdBy => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get settledAt => integer().nullable()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// OPERATIONAL LINES
/// ===============================================================

class OperationalLines extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get code => text().nullable()();

  TextColumn get description => text().nullable()();

  /// Stored as a decimal string, e.g. "2.5".
  TextColumn get commissionRate => text().withDefault(const Constant('0'))();

  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// DAILY REGISTERS
/// ===============================================================

class DailyRegisters extends Table {
  TextColumn get id => text()();

  /// Calendar date represented as YYYY-MM-DD.
  TextColumn get registerDate => text()();

  TextColumn get openingBalance => text().withDefault(const Constant('0'))();

  TextColumn get closingBalance => text().nullable()();

  TextColumn get expectedBalance => text().nullable()();

  TextColumn get actualBalance => text().nullable()();

  TextColumn get variance => text().nullable()();

  TextColumn get status => text().withDefault(const Constant('OPEN'))();

  TextColumn get openedBy => text().nullable()();

  TextColumn get closedBy => text().nullable()();

  IntColumn get openedAt => integer()();

  IntColumn get closedAt => integer().nullable()();

  TextColumn get notes => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {registerDate},
  ];
}

/// ===============================================================
/// COMMISSION PAYOUTS
/// ===============================================================

class CommissionPayouts extends Table {
  TextColumn get id => text()();

  TextColumn get userId => text().nullable()();

  TextColumn get operationalLineId => text().nullable()();

  TextColumn get amount => text()();

  TextColumn get currency => text().withDefault(const Constant('TZS'))();

  TextColumn get status => text().withDefault(const Constant('PENDING'))();

  TextColumn get referenceNumber => text().nullable()();

  TextColumn get notes => text().nullable()();

  IntColumn get paidAt => integer().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// AUDIT LOGS
/// ===============================================================

class AuditLogs extends Table {
  TextColumn get id => text()();

  TextColumn get actorUserId => text().nullable()();

  TextColumn get action => text()();

  TextColumn get entityType => text().nullable()();

  TextColumn get entityId => text().nullable()();

  TextColumn get oldValue => text().nullable()();

  TextColumn get newValue => text().nullable()();

  TextColumn get ipAddress => text().nullable()();

  TextColumn get deviceId => text().nullable()();

  IntColumn get createdAt => integer()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// APP NOTIFICATIONS
/// ===============================================================

class AppNotifications extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  TextColumn get body => text()();

  TextColumn get notificationType =>
      text().withDefault(const Constant('GENERAL'))();

  BoolColumn get isRead => boolean().withDefault(const Constant(false))();

  IntColumn get readAt => integer().nullable()();

  TextColumn get payload => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// APP SETTINGS
/// ===============================================================

class AppSettings extends Table {
  TextColumn get id => text()();

  TextColumn get settingKey => text()();

  TextColumn get settingValue => text()();

  TextColumn get description => text().nullable()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {settingKey},
  ];
}

/// ===============================================================
/// SYNC OUTBOX
/// ===============================================================

class SyncOutbox extends Table {
  TextColumn get id => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  TextColumn get operation => text()();

  /// Serialized JSON payload waiting to be sent to the backend.
  TextColumn get payload => text()();

  TextColumn get status => text().withDefault(const Constant('PENDING'))();

  IntColumn get attempts => integer().withDefault(const Constant(0))();

  IntColumn get nextRetryAt => integer().nullable()();

  TextColumn get lastError => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get acknowledgedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// MASTER CAPITAL
/// ===============================================================

class MasterCapitals extends Table {
  TextColumn get id => text()();

  /// Monetary values are stored as decimal strings.
  TextColumn get amount => text()();

  TextColumn get currency => text().withDefault(const Constant('TZS'))();

  TextColumn get description => text().nullable()();

  TextColumn get createdBy => text().nullable()();

  TextColumn get updatedBy => text().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// CAPITAL MOVEMENTS
/// ===============================================================

class CapitalMovements extends Table {
  TextColumn get id => text()();

  /// Flexible type code; actual business types will be confirmed later.
  TextColumn get movementType => text()();

  /// Monetary values are stored as decimal strings.
  TextColumn get amount => text()();

  TextColumn get currency => text().withDefault(const Constant('TZS'))();

  TextColumn get description => text().nullable()();

  TextColumn get referenceNumber => text().nullable()();

  TextColumn get relatedAccountId => text().nullable()();

  TextColumn get relatedNetworkId => text().nullable()();

  TextColumn get createdBy => text().nullable()();

  IntColumn get movementAt => integer()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// CAPITAL INJECTIONS
/// ===============================================================

class CapitalInjections extends Table {
  TextColumn get id => text()();

  /// Monetary values are stored as decimal strings.
  TextColumn get amount => text()();

  TextColumn get currency => text().withDefault(const Constant('TZS'))();

  TextColumn get source => text().nullable()();

  TextColumn get referenceNumber => text().nullable()();

  TextColumn get notes => text().nullable()();

  TextColumn get createdBy => text().nullable()();

  IntColumn get injectedAt => integer()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// ===============================================================
/// LIPA FEE RULES
/// ===============================================================

class LipaFeeRules extends Table {
  TextColumn get id => text()();

  TextColumn get ruleKey => text()();

  TextColumn get ruleName => text()();

  TextColumn get serviceCode => text().nullable()();

  /// JSON configuration. Its structure will follow the confirmed fee contract.
  TextColumn get configuration => text()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  IntColumn get effectiveFrom => integer().nullable()();

  IntColumn get effectiveUntil => integer().nullable()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get deletedAt => integer().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();

  IntColumn get syncVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ruleKey},
  ];
}
