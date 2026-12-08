import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurityTokenService {
  SecurityTokenService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _deviceTokenKey = 'wakala_device_security_token';

  Future<String> generateToken({int length = 32}) async {
    if (length < 16 || length > 128) {
      throw ArgumentError.value(
        length,
        'length',
        'Token length must be between 16 and 128 bytes.',
      );
    }

    final random = Random.secure();
    final bytes = List<int>.generate(length, (_) => random.nextInt(256));

    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  Future<String> getOrCreateDeviceToken() async {
    final existing = await _storage.read(key: _deviceTokenKey);

    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final token = await generateToken();

    await _storage.write(key: _deviceTokenKey, value: token);

    return token;
  }

  Future<void> saveDeviceToken(String token) async {
    if (token.trim().isEmpty) {
      throw ArgumentError('Device token cannot be empty.');
    }

    await _storage.write(key: _deviceTokenKey, value: token);
  }

  Future<String?> getDeviceToken() {
    return _storage.read(key: _deviceTokenKey);
  }

  Future<void> clearDeviceToken() {
    return _storage.delete(key: _deviceTokenKey);
  }

  Future<void> regenerateDeviceToken() async {
    final token = await generateToken();

    await _storage.write(key: _deviceTokenKey, value: token);
  }
}
