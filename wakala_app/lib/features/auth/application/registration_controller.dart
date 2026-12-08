import 'package:flutter/foundation.dart';

import '../domain/repositories/auth_repository.dart';

class RegistrationController extends ChangeNotifier {
  RegistrationController({required this._repository});

  final AuthRepository _repository;

  bool _isLoading = false;
  Map<String, dynamic>? _registrationResult;
  String? _errorMessage;
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get registrationResult => _registrationResult;
  String? get errorMessage => _errorMessage;
  bool get isSuccessful => _registrationResult != null;

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<bool> register({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String accountType,
    String? email,
    String? businessName,
    String? deviceId,
    String? deviceName,
    String? devicePlatform,
  }) async {
    if (_isLoading) return false;

    final normalizedName = fullName.trim();
    final normalizedPhone = phoneNumber.trim();
    final normalizedAccountType = accountType.trim();

    if (normalizedName.isEmpty) {
      _errorMessage = 'Ingiza jina lako kamili.';
      _notify();
      return false;
    }

    if (normalizedPhone.isEmpty) {
      _errorMessage = 'Ingiza namba ya simu.';
      _notify();
      return false;
    }

    if (password.isEmpty) {
      _errorMessage = 'Ingiza password.';
      _notify();
      return false;
    }

    if (normalizedAccountType.isEmpty) {
      _errorMessage = 'Chagua aina ya akaunti.';
      _notify();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _registrationResult = null;
    _notify();

    try {
      final result = await _repository.register(
        fullName: normalizedName,
        phoneNumber: normalizedPhone,
        password: password,
        accountType: normalizedAccountType,
        email: _normalizeOptional(email),
        businessName: _normalizeOptional(businessName),
        deviceId: deviceId,
        deviceName: deviceName,
        devicePlatform: devicePlatform,
      );

      _registrationResult = Map<String, dynamic>.unmodifiable(result);
      return true;
    } catch (_) {
      _errorMessage =
          'Usajili haujakamilika. Hakiki taarifa zako '
          'au jaribu tena.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  String? _normalizeOptional(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  void reset() {
    _registrationResult = null;
    _errorMessage = null;
    _isLoading = false;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
