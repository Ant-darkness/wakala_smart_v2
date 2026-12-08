import 'dart:math';

/// Cryptographically secure identifier generation.
abstract final class IdGenerator {
  static final Random _secureRandom = Random.secure();

  /// Generates an RFC 4122 UUID version 4.
  static String uuidV4() {
    final bytes = List<int>.generate(
      16,
      (_) => _secureRandom.nextInt(256),
      growable: false,
    );

    // Version 4.
    bytes[6] = (bytes[6] & 0x0f) | 0x40;

    // RFC 4122 variant.
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));

    final value = hex.join();

    return '${value.substring(0, 8)}-'
        '${value.substring(8, 12)}-'
        '${value.substring(12, 16)}-'
        '${value.substring(16, 20)}-'
        '${value.substring(20, 32)}';
  }

  /// Generates a 32-character hexadecimal identifier.
  static String compactId() {
    final bytes = List<int>.generate(
      16,
      (_) => _secureRandom.nextInt(256),
      growable: false,
    );

    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Generates a prefixed identifier, e.g. `TXN_<uuid>`.
  static String prefixed(String prefix) {
    final normalized = prefix.trim();

    if (normalized.isEmpty) {
      throw ArgumentError.value(prefix, 'prefix', 'Cannot be empty.');
    }

    if (!RegExp(r'^[A-Za-z][A-Za-z0-9_-]{0,19}$').hasMatch(normalized)) {
      throw ArgumentError.value(
        prefix,
        'prefix',
        'Use 1-20 letters, digits, underscores or hyphens; '
            'the first character must be a letter.',
      );
    }

    return '${normalized.toUpperCase()}_${uuidV4()}';
  }
}
