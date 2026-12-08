import '../entities/capital_injection.dart';
import '../entities/capital_movement.dart';
import '../entities/lipa_fee_rule.dart';
import '../entities/master_capital.dart';

abstract class CapitalRepository {
  // Master capital
  Future<List<MasterCapital>> getMasterCapitals();

  Future<MasterCapital?> getMasterCapitalById(String id);

  Future<void> createMasterCapital(MasterCapital capital);

  Future<void> updateMasterCapital(MasterCapital capital);

  Future<void> deleteMasterCapital(String id);

  Stream<List<MasterCapital>> watchMasterCapitals();

  // Capital movements
  Future<List<CapitalMovement>> getCapitalMovements({
    int limit = 100,
    int offset = 0,
  });

  Future<CapitalMovement?> getCapitalMovementById(String id);

  Future<void> createCapitalMovement(CapitalMovement movement);

  Future<void> updateCapitalMovement(CapitalMovement movement);

  Future<void> deleteCapitalMovement(String id);

  Stream<List<CapitalMovement>> watchCapitalMovements();

  // Capital injections
  Future<List<CapitalInjection>> getCapitalInjections({
    int limit = 100,
    int offset = 0,
  });

  Future<CapitalInjection?> getCapitalInjectionById(String id);

  Future<void> createCapitalInjection(CapitalInjection injection);

  Future<void> updateCapitalInjection(CapitalInjection injection);

  Future<void> deleteCapitalInjection(String id);

  Stream<List<CapitalInjection>> watchCapitalInjections();

  // Lipa fee rules
  Future<List<LipaFeeRule>> getLipaFeeRules();

  Future<List<LipaFeeRule>> getActiveLipaFeeRules();

  Future<LipaFeeRule?> getLipaFeeRuleById(String id);

  Future<LipaFeeRule?> getLipaFeeRuleByKey(String ruleKey);

  Future<void> createLipaFeeRule(LipaFeeRule rule);

  Future<void> updateLipaFeeRule(LipaFeeRule rule);

  Future<void> setLipaFeeRuleActive({
    required String id,
    required bool isActive,
  });

  Future<void> deleteLipaFeeRule(String id);

  Stream<List<LipaFeeRule>> watchLipaFeeRules();
}
