import 'package:flutter/foundation.dart';

import '../domain/entities/auth_user.dart';
import '../domain/repositories/auth_repository.dart';

enum AuthSessionStatus {
  initial,
  checking,
  authenticated,
  unauthenticated,
  error,
}

class AuthController extends ChangeNotifier {
  AuthController({required this._repository});

  final AuthRepository _repository;

  AuthSessionStatus _status = AuthSessionStatus.initial;
  AuthUser? _currentUser;
  String? _errorMessage;
  bool _isDisposed = false;

  AuthSessionStatus get status => _status;
  AuthUser? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated =>
      _status == AuthSessionStatus.authenticated && _currentUser != null;

  bool get isLoading => _status == AuthSessionStatus.checking;

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> checkSession() async {
    _status = AuthSessionStatus.checking;
    _errorMessage = null;
    _notify();

    try {
      final user = await _repository.getCurrentUser();

      _currentUser = user;
      _status = user == null
          ? AuthSessionStatus.unauthenticated
          : AuthSessionStatus.authenticated;
    } catch (_) {
      _currentUser = null;
      _status = AuthSessionStatus.error;
      _errorMessage = 'Imeshindikana kuthibitisha session yako.';
    }

    _notify();
  }

  Future<bool> refreshCurrentUser() async {
    try {
      final user = await _repository.getCurrentUser(forceRefresh: true);

      _currentUser = user;
      _status = user == null
          ? AuthSessionStatus.unauthenticated
          : AuthSessionStatus.authenticated;
      _errorMessage = null;
      _notify();

      return user != null;
    } catch (_) {
      _errorMessage = 'Imeshindikana kupata taarifa za akaunti.';
      _notify();
      return false;
    }
  }

  void setAuthenticatedUser(AuthUser user) {
    _currentUser = user;
    _status = AuthSessionStatus.authenticated;
    _errorMessage = null;
    _notify();
  }

  Future<void> logout() async {
    _errorMessage = null;
    _notify();

    try {
      await _repository.logout();
    } catch (_) {
      _errorMessage = 'Logout haikukamilika kikamilifu.';
    } finally {
      _currentUser = null;
      _status = AuthSessionStatus.unauthenticated;
      _notify();
    }
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
