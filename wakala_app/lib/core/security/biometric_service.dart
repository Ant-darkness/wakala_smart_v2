import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  BiometricService({LocalAuthentication? localAuth})
    : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  Future<bool> get isDeviceSupported async {
    try {
      return await _localAuth.isDeviceSupported();
    } on PlatformException {
      return false;
    }
  }

  Future<bool> get canCheckBiometrics async {
    try {
      return await _localAuth.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  Future<List<BiometricType>> get availableBiometrics async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException {
      return [];
    }
  }

  Future<bool> get hasEnrolledBiometrics async {
    final biometrics = await availableBiometrics;
    return biometrics.isNotEmpty;
  }

  Future<bool> authenticate({
    String reason = 'Thibitisha utambulisho wako kuendelea.',
  }) async {
    try {
      if (!await isDeviceSupported) return false;

      return await _localAuth.authenticate(localizedReason: reason);
    } on PlatformException {
      return false;
    }
  }

  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } on PlatformException {
      // Authentication may already have stopped.
    }
  }
}
