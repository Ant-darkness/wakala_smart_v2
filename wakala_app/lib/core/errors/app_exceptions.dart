/// Base exception for application-level errors.
abstract class AppException implements Exception {
  const AppException({required this.message, this.code, this.originalError});

  final String message;
  final String? code;
  final Object? originalError;

  @override
  String toString() {
    return 'AppException(code: $code, message: $message)';
  }
}

/// Network and API communication exceptions.
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code = 'NETWORK_ERROR',
    super.originalError,
  });
}

class NoInternetException extends NetworkException {
  const NoInternetException({
    super.message = 'No internet connection available.',
    super.originalError,
  });
}

class TimeoutException extends NetworkException {
  const TimeoutException({
    super.message = 'The request timed out.',
    super.originalError,
  });
}

class ServerException extends AppException {
  const ServerException({
    required super.message,
    super.code = 'SERVER_ERROR',
    super.originalError,
  });
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = 'Authentication is required.',
    super.code = 'UNAUTHORIZED',
    super.originalError,
  });
}

class ForbiddenException extends AppException {
  const ForbiddenException({
    super.message = 'You do not have permission to perform this action.',
    super.code = 'FORBIDDEN',
    super.originalError,
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'The requested resource was not found.',
    super.code = 'NOT_FOUND',
    super.originalError,
  });
}

/// Local database exceptions.
class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.code = 'DATABASE_ERROR',
    super.originalError,
  });
}

class DataConflictException extends AppException {
  const DataConflictException({
    super.message = 'The data conflicts with an existing record.',
    super.code = 'DATA_CONFLICT',
    super.originalError,
  });
}

/// Input and business-rule exceptions.
class ValidationException extends AppException {
  const ValidationException({
    required super.message,
    super.code = 'VALIDATION_ERROR',
    super.originalError,
  });
}

class BusinessRuleException extends AppException {
  const BusinessRuleException({
    required super.message,
    super.code = 'BUSINESS_RULE_ERROR',
    super.originalError,
  });
}

/// Authentication and security exceptions.
class AuthenticationException extends AppException {
  const AuthenticationException({
    required super.message,
    super.code = 'AUTHENTICATION_ERROR',
    super.originalError,
  });
}

class SessionExpiredException extends AuthenticationException {
  const SessionExpiredException({
    super.message = 'Your session has expired.',
    super.code = 'SESSION_EXPIRED',
    super.originalError,
  });
}

class SecurityException extends AppException {
  const SecurityException({
    required super.message,
    super.code = 'SECURITY_ERROR',
    super.originalError,
  });
}

/// Synchronization exceptions.
class SyncException extends AppException {
  const SyncException({
    required super.message,
    super.code = 'SYNC_ERROR',
    super.originalError,
  });
}

class SyncConflictException extends SyncException {
  const SyncConflictException({
    super.message = 'A synchronization conflict occurred.',
    super.code = 'SYNC_CONFLICT',
    super.originalError,
  });
}

/// Subscription and entitlement exceptions.
class SubscriptionException extends AppException {
  const SubscriptionException({
    required super.message,
    super.code = 'SUBSCRIPTION_ERROR',
    super.originalError,
  });
}

class FeatureLockedException extends SubscriptionException {
  const FeatureLockedException({
    super.message = 'This feature is currently unavailable.',
    super.code = 'FEATURE_LOCKED',
    super.originalError,
  });
}

/// Export and file-operation exceptions.
class FileOperationException extends AppException {
  const FileOperationException({
    required super.message,
    super.code = 'FILE_OPERATION_ERROR',
    super.originalError,
  });
}
