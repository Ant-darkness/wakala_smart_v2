// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debtors_dao.dart';

// ignore_for_file: type=lint
mixin _$DebtorsDaoMixin on DatabaseAccessor<AppDatabase> {
  $DebtorsTable get debtors => attachedDatabase.debtors;
  DebtorsDaoManager get managers => DebtorsDaoManager(this);
}

class DebtorsDaoManager {
  final _$DebtorsDaoMixin _db;
  DebtorsDaoManager(this._db);
  $$DebtorsTableTableManager get debtors =>
      $$DebtorsTableTableManager(_db.attachedDatabase, _db.debtors);
}
