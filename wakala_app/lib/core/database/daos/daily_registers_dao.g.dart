// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_registers_dao.dart';

// ignore_for_file: type=lint
mixin _$DailyRegistersDaoMixin on DatabaseAccessor<AppDatabase> {
  $DailyRegistersTable get dailyRegisters => attachedDatabase.dailyRegisters;
  DailyRegistersDaoManager get managers => DailyRegistersDaoManager(this);
}

class DailyRegistersDaoManager {
  final _$DailyRegistersDaoMixin _db;
  DailyRegistersDaoManager(this._db);
  $$DailyRegistersTableTableManager get dailyRegisters =>
      $$DailyRegistersTableTableManager(
        _db.attachedDatabase,
        _db.dailyRegisters,
      );
}
