import 'app_exceptions.dart';

/// Base class representing an expected application failure.
///
/// Failures are values returned from operations, unlike exceptions which
/// represent thrown errors.
abstract class Failure {
  const Failure({required this.message, this.code, this.originalError});

  final String message;
  final String? code;
  final Object? originalError;

  @override
  String toString() => 'Failure(code: $code, message: $message)';
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code = 'NETWORK_ERROR',
    super.originalError,
  });
}

class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code = 'SERVER_ERROR',
    super.originalError,
  });
}

class AuthenticationFailure extends Failure {
  const AuthenticationFailure({
    required super.message,
    super.code = 'AUTHENTICATION_ERROR',
    super.originalError,
  });
}

class AuthorizationFailure extends Failure {
  const AuthorizationFailure({
    required super.message,
    super.code = 'FORBIDDEN',
    super.originalError,
  });
}

class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code = 'VALIDATION_ERROR',
    super.originalError,
  });
}

class DatabaseFailure extends Failure {
  const DatabaseFailure({
    required super.message,
    super.code = 'DATABASE_ERROR',
    super.originalError,
  });
}

class ConflictFailure extends Failure {
  const ConflictFailure({
    required super.message,
    super.code = 'CONFLICT',
    super.originalError,
  });
}

class SyncFailure extends Failure {
  const SyncFailure({
    required super.message,
    super.code = 'SYNC_ERROR',
    super.originalError,
  });
}

class SubscriptionFailure extends Failure {
  const SubscriptionFailure({
    required super.message,
    super.code = 'SUBSCRIPTION_ERROR',
    super.originalError,
  });
}

class SecurityFailure extends Failure {
  const SecurityFailure({
    required super.message,
    super.code = 'SECURITY_ERROR',
    super.originalError,
  });
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred.',
    super.code = 'UNKNOWN_ERROR',
    super.originalError,
  });
}

/// Converts known application exceptions into typed failures.
abstract final class FailureMapper {
  static Failure fromException(Object error) {
    if (error is NoInternetException) {
      return NetworkFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is TimeoutException) {
      return NetworkFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is UnauthorizedException) {
      return AuthenticationFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is AuthenticationException) {
      return AuthenticationFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is ForbiddenException) {
      return AuthorizationFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is ValidationException) {
      return ValidationFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is DataConflictException) {
      return ConflictFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is SyncConflictException) {
      return ConflictFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is DatabaseException) {
      return DatabaseFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is SyncException) {
      return SyncFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is SubscriptionException) {
      return SubscriptionFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is SecurityException) {
      return SecurityFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is ServerException) {
      return ServerFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    if (error is NetworkException) {
      return NetworkFailure(
        message: error.message,
        code: error.code,
        originalError: error.originalError,
      );
    }

    return UnknownFailure(
      message: 'An unexpected error occurred.',
      originalError: error,
    );
  }
}
