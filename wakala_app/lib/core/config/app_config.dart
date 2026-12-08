
abstract final class AppConfig {
  static const String appName = 'WAKALA SMART';

  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String _apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static bool get isProduction => environment == 'production';

  static Uri get apiBaseUri {
    if (_apiBaseUrl.trim().isEmpty) {
      throw StateError(
        'API_BASE_URL is required. '
        'Provide it using --dart-define=API_BASE_URL=...',
      );
    }

    final uri = Uri.tryParse(_apiBaseUrl);

    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw StateError('API_BASE_URL is not a valid HTTP(S) URL.');
    }

    if (isProduction && uri.scheme != 'https') {
      throw StateError(
        'Production environments must use HTTPS.',
      );
    }

    return uri;
  }

  static const Duration connectionTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  static const int syncBatchSize = 50;
}
