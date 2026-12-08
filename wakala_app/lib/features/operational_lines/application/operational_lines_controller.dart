import 'package:flutter/foundation.dart';

import '../domain/entities/operational_line.dart';
import '../domain/repositories/operational_lines_repository.dart';

class OperationalLinesController extends ChangeNotifier {
  OperationalLinesController({required this._repository});

  final OperationalLinesRepository _repository;

  List<OperationalLine> _lines = const [];

  bool _isLoading = false;
  bool _isSaving = false;

  String? _errorMessage;

  List<OperationalLine> get lines => List.unmodifiable(_lines);

  List<OperationalLine> get activeLines =>
      List.unmodifiable(_lines.where((line) => line.isActive));

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  int get activeCount => _lines.where((line) => line.isActive).length;

  Future<void> loadLines({int limit = 100, int offset = 0}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getAll(limit: limit, offset: offset);

      _lines = List.unmodifiable(result);
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata operational lines.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActiveLines() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getActive();

      _lines = List.unmodifiable(result);
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata operational lines active.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OperationalLine?> getLineById(String id) async {
    try {
      return await _repository.getById(id);
    } catch (error) {
      _errorMessage = 'Imeshindikana kupata taarifa za operational line.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> createLine(OperationalLine line) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.create(line);
      await _reloadAfterMutation();
      return true;
    } catch (error) {
      _errorMessage = 'Imeshindikana kuhifadhi operational line.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateLine(OperationalLine line) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final affectedRows = await _repository.update(line);

      if (affectedRows == 0) {
        _errorMessage = 'Operational line haijapatikana au haijasasishwa.';
        return false;
      }

      await _reloadAfterMutation();
      return true;
    } catch (error) {
      _errorMessage = 'Imeshindikana kusasisha operational line.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> setLineActive({
    required String id,
    required bool isActive,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final affectedRows = await _repository.setActive(
        id: id,
        isActive: isActive,
        updatedAt: DateTime.now(),
      );

      if (affectedRows == 0) {
        _errorMessage = 'Operational line haijapatikana.';
        return false;
      }

      await _reloadAfterMutation();
      return true;
    } catch (error) {
      _errorMessage = 'Imeshindikana kubadilisha hali ya operational line.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteLine(String id) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final affectedRows = await _repository.softDelete(
        id: id,
        deletedAt: DateTime.now(),
      );

      if (affectedRows == 0) {
        _errorMessage = 'Operational line haijapatikana.';
        return false;
      }

      await _reloadAfterMutation();
      return true;
    } catch (error) {
      _errorMessage = 'Imeshindikana kufuta operational line.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadLines();
  }

  void clearError() {
    if (_errorMessage == null) return;

    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _reloadAfterMutation() async {
    final result = await _repository.getAll();
    _lines = List.unmodifiable(result);
  }
}
