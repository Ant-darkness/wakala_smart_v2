import 'package:flutter/foundation.dart';

import '../domain/entities/auth_tokens.dart';
import '../domain/entities/auth_user.dart';
import '../domain/repositories/auth_repository.dart';

class LoginController extends ChangeNotifier {
  LoginController({required this._repository});

  final AuthRepository _repository;

  bool _isLoading = false;
  AuthUser? _user;
  AuthTokens? _tokens;
  String? _errorMessage;
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  AuthUser? get user => _user;
  AuthTokens? get tokens => _tokens;
  String? get errorMessage => _errorMessage;
  bool get isSuccessful => _user != null && _tokens != null;

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<bool> login({
    required String phoneNumber,
    required String password,
    String? deviceId,
    String? deviceName,
    String? devicePlatform,
  }) async {
    if (_isLoading) return false;

    final normalizedPhone = phoneNumber.trim();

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

    _isLoading = true;
    _errorMessage = null;
    _user = null;
    _tokens = null;
    _notify();

    try {
      final result = await _repository.login(
        phoneNumber: normalizedPhone,
        password: password,
        deviceId: deviceId,
        deviceName: deviceName,
        devicePlatform: devicePlatform,
      );

      _user = result.$1;
      _tokens = result.$2;

      return true;
    } catch (_) {
      _errorMessage =
          'Imeshindikana kuingia. Hakiki taarifa zako '
          'au jaribu tena.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  void reset() {
    _user = null;
    _tokens = null;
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
