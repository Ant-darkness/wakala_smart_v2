import 'package:flutter/foundation.dart';

import '../domain/entities/capital_injection.dart';
import '../domain/entities/capital_movement.dart';
import '../domain/entities/master_capital.dart';
import '../domain/repositories/capital_repository.dart';

class CapitalController extends ChangeNotifier {
  CapitalController({required this._repository});

  final CapitalRepository _repository;

  List<MasterCapital> _masterCapitals = [];
  List<CapitalMovement> _movements = [];
  List<CapitalInjection> _injections = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<MasterCapital> get masterCapitals => List.unmodifiable(_masterCapitals);

  List<CapitalMovement> get movements => List.unmodifiable(_movements);

  List<CapitalInjection> get injections => List.unmodifiable(_injections);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> loadAll() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final results = await Future.wait([
        _repository.getMasterCapitals(),
        _repository.getCapitalMovements(),
        _repository.getCapitalInjections(),
      ]);

      _masterCapitals = results[0] as List<MasterCapital>;
      _movements = results[1] as List<CapitalMovement>;
      _injections = results[2] as List<CapitalInjection>;
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadMasterCapitals() async {
    await _perform(() async {
      _masterCapitals = await _repository.getMasterCapitals();
    });
  }

  Future<void> loadMovements({int limit = 100, int offset = 0}) async {
    await _perform(() async {
      _movements = await _repository.getCapitalMovements(
        limit: limit,
        offset: offset,
      );
    });
  }

  Future<void> loadInjections({int limit = 100, int offset = 0}) async {
    await _perform(() async {
      _injections = await _repository.getCapitalInjections(
        limit: limit,
        offset: offset,
      );
    });
  }

  Future<MasterCapital?> getMasterCapitalById(String id) {
    return _repository.getMasterCapitalById(id);
  }

  Future<void> createMasterCapital(MasterCapital capital) async {
    await _perform(() async {
      await _repository.createMasterCapital(capital);
      _masterCapitals = await _repository.getMasterCapitals();
    });
  }

  Future<void> updateMasterCapital(MasterCapital capital) async {
    await _perform(() async {
      await _repository.updateMasterCapital(capital);
      _masterCapitals = await _repository.getMasterCapitals();
    });
  }

  Future<void> deleteMasterCapital(String id) async {
    await _perform(() async {
      await _repository.deleteMasterCapital(id);
      _masterCapitals = await _repository.getMasterCapitals();
    });
  }

  Future<void> createMovement(CapitalMovement movement) async {
    await _perform(() async {
      await _repository.createCapitalMovement(movement);
      _movements = await _repository.getCapitalMovements();
    });
  }

  Future<void> updateMovement(CapitalMovement movement) async {
    await _perform(() async {
      await _repository.updateCapitalMovement(movement);
      _movements = await _repository.getCapitalMovements();
    });
  }

  Future<void> deleteMovement(String id) async {
    await _perform(() async {
      await _repository.deleteCapitalMovement(id);
      _movements = await _repository.getCapitalMovements();
    });
  }

  Future<void> createInjection(CapitalInjection injection) async {
    await _perform(() async {
      await _repository.createCapitalInjection(injection);
      _injections = await _repository.getCapitalInjections();
    });
  }

  Future<void> updateInjection(CapitalInjection injection) async {
    await _perform(() async {
      await _repository.updateCapitalInjection(injection);
      _injections = await _repository.getCapitalInjections();
    });
  }

  Future<void> deleteInjection(String id) async {
    await _perform(() async {
      await _repository.deleteCapitalInjection(id);
      _injections = await _repository.getCapitalInjections();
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
