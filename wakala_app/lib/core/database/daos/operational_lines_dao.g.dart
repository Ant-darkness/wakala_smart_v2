// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operational_lines_dao.dart';

// ignore_for_file: type=lint
mixin _$OperationalLinesDaoMixin on DatabaseAccessor<AppDatabase> {
  $OperationalLinesTable get operationalLines =>
      attachedDatabase.operationalLines;
  OperationalLinesDaoManager get managers => OperationalLinesDaoManager(this);
}

class OperationalLinesDaoManager {
  final _$OperationalLinesDaoMixin _db;
  OperationalLinesDaoManager(this._db);
  $$OperationalLinesTableTableManager get operationalLines =>
      $$OperationalLinesTableTableManager(
        _db.attachedDatabase,
        _db.operationalLines,
      );
}
