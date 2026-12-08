import 'package:drift/drift.dart';

/// Stores synchronization state for the local application.
///
/// This table tracks push/pull synchronization progress,
/// timestamps, cursors and recent synchronization errors.
class LocalSyncStateTable extends Table {
  /// Stable identifier for the synchronization scope.
  ///
  /// Example: "main", "transactions", "users".
  TextColumn get id => text()();

  /// Current synchronization status.
  ///
  /// Expected values:
  /// IDLE, RUNNING, SUCCESS, FAILED.
  TextColumn get status => text().withDefault(const Constant('IDLE'))();

  /// Cursor returned by the backend pull endpoint.
  /// Used to continue incremental synchronization.
  TextColumn get pullCursor => text().nullable()();

  /// Last attempted synchronization timestamp (Unix milliseconds).
  IntColumn get lastSyncAt => integer().nullable()();

  /// Last successful synchronization timestamp (Unix milliseconds).
  IntColumn get lastSuccessfulSyncAt => integer().nullable()();

  /// Last successful push timestamp (Unix milliseconds).
  IntColumn get lastSuccessfulPushAt => integer().nullable()();

  /// Last successful pull timestamp (Unix milliseconds).
  IntColumn get lastSuccessfulPullAt => integer().nullable()();

  /// Number of consecutive failed synchronization attempts.
  IntColumn get failureCount => integer().withDefault(const Constant(0))();

  /// Most recent synchronization error message.
  TextColumn get lastError => text().nullable()();

  /// Device identifier associated with this synchronization state.
  TextColumn get deviceId => text().nullable()();

  /// Server timestamp or version used to detect changes.
  TextColumn get serverVersion => text().nullable()();

  /// Unix timestamp in milliseconds when the record was created.
  IntColumn get createdAt => integer()();

  /// Unix timestamp in milliseconds when the record was updated.
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
