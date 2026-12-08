// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lipa_fee_rules_dao.dart';

// ignore_for_file: type=lint
mixin _$LipaFeeRulesDaoMixin on DatabaseAccessor<AppDatabase> {
  $LipaFeeRulesTable get lipaFeeRules => attachedDatabase.lipaFeeRules;
  LipaFeeRulesDaoManager get managers => LipaFeeRulesDaoManager(this);
}

class LipaFeeRulesDaoManager {
  final _$LipaFeeRulesDaoMixin _db;
  LipaFeeRulesDaoManager(this._db);
  $$LipaFeeRulesTableTableManager get lipaFeeRules =>
      $$LipaFeeRulesTableTableManager(_db.attachedDatabase, _db.lipaFeeRules);
}
