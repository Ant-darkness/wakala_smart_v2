import 'package:flutter/foundation.dart';

import '../domain/entities/account_balance.dart';
import '../domain/entities/financial_account.dart';
import '../domain/repositories/accounts_repository.dart';

class AccountsController extends ChangeNotifier {
  AccountsController({required this._repository});

  final AccountsRepository _repository;

  List<FinancialAccount> _accounts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<FinancialAccount> get accounts => List.unmodifiable(_accounts);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  int get activeCount => _accounts.where((account) => account.isActive).length;

  int get inactiveCount =>
      _accounts.where((account) => !account.isActive).length;

  Future<void> loadAccounts() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _accounts = await _repository.getAll();
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata akaunti: $error';
    } finally {
      _setLoading(false);
    }
  }

  Future<FinancialAccount?> getAccountById(String id) async {
    try {
      return await _repository.getById(id);
    } catch (error) {
      _setError('Imeshindikana kupata taarifa za akaunti: $error');
      return null;
    }
  }

  Future<AccountBalance?> getAccountBalance(String accountId) async {
    try {
      return await _repository.getBalance(accountId);
    } catch (error) {
      _setError('Imeshindikana kupata salio la akaunti: $error');
      return null;
    }
  }

  Future<bool> createAccount(FinancialAccount account) async {
    _errorMessage = null;

    try {
      await _repository.create(account);
      await _reloadAccounts();
      return true;
    } catch (error) {
      _setError('Imeshindikana kuhifadhi akaunti: $error');
      return false;
    }
  }

  Future<bool> updateAccount(FinancialAccount account) async {
    _errorMessage = null;

    try {
      final affectedRows = await _repository.update(account);

      if (affectedRows == 0) {
        _setError('Akaunti haijapatikana au haijabadilishwa.');
        return false;
      }

      await _reloadAccounts();
      return true;
    } catch (error) {
      _setError('Imeshindikana kusasisha akaunti: $error');
      return false;
    }
  }

  Future<bool> updateAccountBalance({
    required String id,
    required String balance,
    required DateTime updatedAt,
  }) async {
    _errorMessage = null;

    try {
      final affectedRows = await _repository.updateBalance(
        id: id,
        balance: balance,
        updatedAt: updatedAt,
      );

      if (affectedRows == 0) {
        _setError('Salio halikubadilishwa. Akaunti haijapatikana.');
        return false;
      }

      await _reloadAccounts();
      return true;
    } catch (error) {
      _setError('Imeshindikana kusasisha salio: $error');
      return false;
    }
  }

  Future<bool> deleteAccount({
    required String id,
    required DateTime deletedAt,
  }) async {
    _errorMessage = null;

    try {
      final affectedRows = await _repository.softDelete(
        id: id,
        deletedAt: deletedAt,
      );

      if (affectedRows == 0) {
        _setError('Akaunti haijapatikana au tayari imefutwa.');
        return false;
      }

      await _reloadAccounts();
      return true;
    } catch (error) {
      _setError('Imeshindikana kufuta akaunti: $error');
      return false;
    }
  }

  Future<void> refresh() {
    return loadAccounts();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _reloadAccounts() async {
    _accounts = await _repository.getAll();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
}
