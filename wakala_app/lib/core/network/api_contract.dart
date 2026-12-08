abstract final class ApiContract {
  ApiContract._();

  static const String apiVersion = '/api/v1';

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  static const String contentTypeJson = 'application/json';
  static const String acceptJson = 'application/json';

  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';

  static const String requestIdHeader = 'X-Request-ID';
  static const String idempotencyKeyHeader = 'Idempotency-Key';

  static const int defaultPage = 1;
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
}
