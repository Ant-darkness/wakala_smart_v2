import 'dart:async';

import '../network/secure_session_store.dart';

class SessionManager {
  SessionManager({required this._sessionStore});

  final SecureSessionStore _sessionStore;

  final StreamController<bool> _sessionController =
      StreamController<bool>.broadcast();

  bool _isDisposed = false;

  Stream<bool> get sessionChanges => _sessionController.stream;

  Future<bool> get hasActiveSession => _sessionStore.hasSession;

  Future<String?> get currentUserId => _sessionStore.getUserId();

  Future<String?> get accessToken => _sessionStore.getAccessToken();

  Future<void> startSession({
    required String accessToken,
    String? refreshToken,
    String? userId,
  }) async {
    if (accessToken.trim().isEmpty) {
      throw ArgumentError('Access token cannot be empty.');
    }

    await _sessionStore.saveSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      userId: userId,
    );

    _emitSessionState(true);
  }

  Future<void> endSession() async {
    await _sessionStore.clearSession();
    _emitSessionState(false);
  }

  Future<void> updateAccessToken(String token) async {
    if (token.trim().isEmpty) {
      throw ArgumentError('Access token cannot be empty.');
    }

    await _sessionStore.saveAccessToken(token);
    _emitSessionState(true);
  }

  Future<void> updateRefreshToken(String token) {
    if (token.trim().isEmpty) {
      throw ArgumentError('Refresh token cannot be empty.');
    }

    return _sessionStore.saveRefreshToken(token);
  }

  Future<void> restoreSession() async {
    final active = await _sessionStore.hasSession;
    _emitSessionState(active);
  }

  void _emitSessionState(bool active) {
    if (!_isDisposed && !_sessionController.isClosed) {
      _sessionController.add(active);
    }
  }

  Future<void> dispose() async {
    if (_isDisposed) return;

    _isDisposed = true;
    await _sessionController.close();
  }
}
