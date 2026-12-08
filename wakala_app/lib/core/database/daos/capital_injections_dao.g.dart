// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capital_injections_dao.dart';

// ignore_for_file: type=lint
mixin _$CapitalInjectionsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CapitalInjectionsTable get capitalInjections =>
      attachedDatabase.capitalInjections;
  CapitalInjectionsDaoManager get managers => CapitalInjectionsDaoManager(this);
}

class CapitalInjectionsDaoManager {
  final _$CapitalInjectionsDaoMixin _db;
  CapitalInjectionsDaoManager(this._db);
  $$CapitalInjectionsTableTableManager get capitalInjections =>
      $$CapitalInjectionsTableTableManager(
        _db.attachedDatabase,
        _db.capitalInjections,
      );
}
