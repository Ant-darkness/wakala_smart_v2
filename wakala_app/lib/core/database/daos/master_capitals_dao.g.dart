// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'master_capitals_dao.dart';

// ignore_for_file: type=lint
mixin _$MasterCapitalsDaoMixin on DatabaseAccessor<AppDatabase> {
  $MasterCapitalsTable get masterCapitals => attachedDatabase.masterCapitals;
  MasterCapitalsDaoManager get managers => MasterCapitalsDaoManager(this);
}

class MasterCapitalsDaoManager {
  final _$MasterCapitalsDaoMixin _db;
  MasterCapitalsDaoManager(this._db);
  $$MasterCapitalsTableTableManager get masterCapitals =>
      $$MasterCapitalsTableTableManager(
        _db.attachedDatabase,
        _db.masterCapitals,
      );
}
