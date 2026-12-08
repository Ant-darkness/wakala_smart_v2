import '../entities/auth_tokens.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  /// Authenticates a user and establishes a secure local session.
  Future<(AuthUser, AuthTokens)> login({
    required String phoneNumber,
    required String password,
    String? deviceId,
    String? deviceName,
    String? devicePlatform,
  });

  /// Registers a new user.
  ///
  /// Returns the backend response because registration may require
  /// an additional verification step before a session is established.
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String accountType,
    String? email,
    String? businessName,
    String? deviceId,
    String? deviceName,
    String? devicePlatform,
  });

  /// Ends the remote session and clears locally stored credentials.
  Future<void> logout();

  /// Refreshes an expired access token using the refresh token.
  Future<AuthTokens> refreshSession();

  /// Gets the current authenticated user.
  ///
  /// When [forceRefresh] is false, an offline cached profile may be used
  /// if the request fails because of a network connection problem.
  Future<AuthUser?> getCurrentUser({bool forceRefresh = false});

  /// Requests a password reset.
  ///
  /// Payload keys must match the backend contract.
  Future<Map<String, dynamic>> forgotPassword({
    required Map<String, dynamic> payload,
  });

  /// Completes a password reset.
  ///
  /// Payload keys must match the backend contract.
  Future<Map<String, dynamic>> resetPassword({
    required Map<String, dynamic> payload,
  });

  /// Changes the password of the authenticated user.
  ///
  /// Payload keys must match the backend contract.
  Future<Map<String, dynamic>> changePassword({
    required Map<String, dynamic> payload,
  });
}
