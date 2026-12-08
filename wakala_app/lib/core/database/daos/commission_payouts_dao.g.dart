// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_payouts_dao.dart';

// ignore_for_file: type=lint
mixin _$CommissionPayoutsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CommissionPayoutsTable get commissionPayouts =>
      attachedDatabase.commissionPayouts;
  CommissionPayoutsDaoManager get managers => CommissionPayoutsDaoManager(this);
}

class CommissionPayoutsDaoManager {
  final _$CommissionPayoutsDaoMixin _db;
  CommissionPayoutsDaoManager(this._db);
  $$CommissionPayoutsTableTableManager get commissionPayouts =>
      $$CommissionPayoutsTableTableManager(
        _db.attachedDatabase,
        _db.commissionPayouts,
      );
}
