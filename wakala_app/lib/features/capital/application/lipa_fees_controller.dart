import 'package:flutter/foundation.dart';

import '../domain/entities/lipa_fee_rule.dart';
import '../domain/repositories/capital_repository.dart';

class LipaFeesController extends ChangeNotifier {
  LipaFeesController({required this._repository});

  final CapitalRepository _repository;

  List<LipaFeeRule> _rules = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<LipaFeeRule> get rules => List.unmodifiable(_rules);

  List<LipaFeeRule> get activeRules =>
      List.unmodifiable(_rules.where((rule) => rule.isActive));

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> loadRules() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _rules = await _repository.getLipaFeeRules();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadActiveRules() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _rules = await _repository.getActiveLipaFeeRules();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<LipaFeeRule?> getRuleById(String id) {
    return _repository.getLipaFeeRuleById(id);
  }

  Future<LipaFeeRule?> getRuleByKey(String ruleKey) {
    return _repository.getLipaFeeRuleByKey(ruleKey);
  }

  Future<void> createRule(LipaFeeRule rule) async {
    await _perform(() async {
      await _repository.createLipaFeeRule(rule);
      _rules = await _repository.getLipaFeeRules();
    });
  }

  Future<void> updateRule(LipaFeeRule rule) async {
    await _perform(() async {
      await _repository.updateLipaFeeRule(rule);
      _rules = await _repository.getLipaFeeRules();
    });
  }

  Future<void> setRuleActive({
    required String id,
    required bool isActive,
  }) async {
    await _perform(() async {
      await _repository.setLipaFeeRuleActive(id: id, isActive: isActive);
      _rules = await _repository.getLipaFeeRules();
    });
  }

  Future<void> deleteRule(String id) async {
    await _perform(() async {
      await _repository.deleteLipaFeeRule(id);
      _rules = await _repository.getLipaFeeRules();
    });
  }

  Future<void> _perform(Future<void> Function() action) async {
    _errorMessage = null;

    try {
      await action();
    } catch (error) {
      _errorMessage = error.toString();
    }

    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
