import '../../../../core/database/daos/accounts_dao.dart';
import '../../domain/entities/account_balance.dart';
import '../../domain/entities/financial_account.dart';
import '../../domain/repositories/accounts_repository.dart';
import '../models/account_balance_model.dart';
import '../models/financial_account_model.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  AccountsRepositoryImpl({required this._dao});

  final AccountsDao _dao;

  @override
  Future<List<FinancialAccount>> getAll() async {
    final records = await _dao.getAll();

    return records
        .map(FinancialAccountModel.fromDatabase)
        .toList(growable: false);
  }

  @override
  Stream<List<FinancialAccount>> watchAll() {
    return _dao.watchAll().map(
      (records) => records
          .map(FinancialAccountModel.fromDatabase)
          .toList(growable: false),
    );
  }

  @override
  Future<FinancialAccount?> getById(String id) async {
    final record = await _dao.getById(id);

    if (record == null) return null;

    return FinancialAccountModel.fromDatabase(record);
  }

  @override
  Future<FinancialAccount?> getByName(String name) async {
    final record = await _dao.getByName(name);

    if (record == null) return null;

    return FinancialAccountModel.fromDatabase(record);
  }

  @override
  Future<int> create(FinancialAccount account) {
    return _dao.create(FinancialAccountModel.fromEntity(account).toCompanion());
  }

  @override
  Future<int> update(FinancialAccount account) {
    return _dao.updateAccount(
      FinancialAccountModel.fromEntity(account).toCompanion(),
    );
  }

  @override
  Future<int> updateBalance({
    required String id,
    required String balance,
    required DateTime updatedAt,
  }) {
    return _dao.updateBalance(
      id: id,
      balance: balance,
      updatedAt: updatedAt.toUtc().millisecondsSinceEpoch ~/ 1000,
    );
  }

  @override
  Future<int> softDelete({required String id, required DateTime deletedAt}) {
    return _dao.softDelete(
      id: id,
      deletedAt: deletedAt.toUtc().millisecondsSinceEpoch ~/ 1000,
    );
  }

  @override
  Future<bool> exists(String id) {
    return _dao.exists(id);
  }

  @override
  Future<int> countActive() {
    return _dao.countActive();
  }

  @override
  Future<AccountBalance?> getBalance(String accountId) async {
    final record = await _dao.getById(accountId);

    if (record == null) return null;

    final account = FinancialAccountModel.fromDatabase(record);

    return AccountBalanceModel.fromAccount(account);
  }
}
