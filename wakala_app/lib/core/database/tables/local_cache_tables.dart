import 'package:drift/drift.dart';

/// Stores temporary and cached application data locally.
class LocalCacheTables extends Table {
  TextColumn get id => text()();

  /// Unique identifier for a cached item.
  TextColumn get cacheKey => text()();

  /// Optional grouping, e.g. USERS, DASHBOARD, PRODUCTS.
  TextColumn get cacheGroup => text().nullable()();

  /// JSON-serialized cached value.
  TextColumn get cacheValue => text()();

  /// Optional content type, e.g. application/json.
  TextColumn get contentType => text().nullable()();

  /// Unix timestamp in milliseconds.
  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  IntColumn get expiresAt => integer().nullable()();

  IntColumn get accessCount => integer().withDefault(const Constant(0))();

  IntColumn get lastAccessedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {cacheKey},
  ];
}
