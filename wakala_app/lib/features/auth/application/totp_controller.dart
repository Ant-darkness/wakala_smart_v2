import 'package:flutter/foundation.dart';

import '../data/models/totp_setup_model.dart';

typedef TotpSetupCallback = Future<TotpSetupModel> Function();

typedef TotpVerifyCallback = Future<bool> Function(String code);

class TotpController extends ChangeNotifier {
  TotpController({required this._setupTotp, required this._verifyTotp});

  final TotpSetupCallback _setupTotp;
  final TotpVerifyCallback _verifyTotp;

  bool _isLoading = false;
  bool _isVerified = false;
  TotpSetupModel? _setup;
  String? _errorMessage;
  bool _isDisposed = false;

  bool get isLoading => _isLoading;
  bool get isVerified => _isVerified;
  TotpSetupModel? get setup => _setup;
  String? get errorMessage => _errorMessage;
  bool get hasSetup => _setup != null;

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  Future<bool> generateSetup() async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    _isVerified = false;
    _setup = null;
    _notify();

    try {
      _setup = await _setupTotp();
      return true;
    } catch (_) {
      _errorMessage = 'Imeshindikana kuanzisha TOTP. Jaribu tena.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> verifyCode(String code) async {
    if (_isLoading) return false;

    final normalizedCode = code.trim();

    if (!RegExp(r'^\d{6}$').hasMatch(normalizedCode)) {
      _errorMessage = 'Ingiza namba ya uthibitisho yenye tarakimu 6.';
      _notify();
      return false;
    }

    if (_setup == null) {
      _errorMessage = 'Anzisha TOTP kabla ya kuthibitisha code.';
      _notify();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final verified = await _verifyTotp(normalizedCode);
      _isVerified = verified;

      if (!verified) {
        _errorMessage = 'Code si sahihi au muda wake umeisha.';
      }

      return verified;
    } catch (_) {
      _isVerified = false;
      _errorMessage = 'Imeshindikana kuthibitisha code. Jaribu tena.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void reset() {
    _setup = null;
    _isVerified = false;
    _isLoading = false;
    _errorMessage = null;
    _notify();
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
