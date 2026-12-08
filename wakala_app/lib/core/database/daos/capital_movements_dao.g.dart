// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'capital_movements_dao.dart';

// ignore_for_file: type=lint
mixin _$CapitalMovementsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CapitalMovementsTable get capitalMovements =>
      attachedDatabase.capitalMovements;
  CapitalMovementsDaoManager get managers => CapitalMovementsDaoManager(this);
}

class CapitalMovementsDaoManager {
  final _$CapitalMovementsDaoMixin _db;
  CapitalMovementsDaoManager(this._db);
  $$CapitalMovementsTableTableManager get capitalMovements =>
      $$CapitalMovementsTableTableManager(
        _db.attachedDatabase,
        _db.capitalMovements,
      );
}
