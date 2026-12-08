import '../entities/account_balance.dart';
import '../entities/financial_account.dart';

abstract class AccountsRepository {
  Future<List<FinancialAccount>> getAll();

  Stream<List<FinancialAccount>> watchAll();

  Future<FinancialAccount?> getById(String id);

  Future<FinancialAccount?> getByName(String name);

  Future<int> create(FinancialAccount account);

  Future<int> update(FinancialAccount account);

  Future<int> updateBalance({
    required String id,
    required String balance,
    required DateTime updatedAt,
  });

  Future<int> softDelete({required String id, required DateTime deletedAt});

  Future<bool> exists(String id);

  Future<int> countActive();

  Future<AccountBalance?> getBalance(String accountId);
}
