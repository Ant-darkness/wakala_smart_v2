import '../../domain/entities/auth_tokens.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/login_request_model.dart';
import '../models/register_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remoteDatasource,
    required this._localDatasource,
  });

  final AuthRemoteDatasource _remoteDatasource;
  final AuthLocalDatasource _localDatasource;

  @override
  Future<(AuthUser, AuthTokens)> login({
    required String phoneNumber,
    required String password,
    String? deviceId,
    String? deviceName,
    String? devicePlatform,
  }) async {
    final request = LoginRequestModel(
      phoneNumber: phoneNumber,
      password: password,
      deviceId: deviceId,
      deviceName: deviceName,
      devicePlatform: devicePlatform,
    );

    final result = await _remoteDatasource.login(request: request);

    await _localDatasource.saveSession(
      user: result.user,
      tokens: result.tokens,
    );

    return (result.user, result.tokens);
  }

  @override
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
  }) async {
    final request = RegisterRequestModel(
      fullName: fullName,
      phoneNumber: phoneNumber,
      password: password,
      accountType: accountType,
      email: email,
      businessName: businessName,
      deviceId: deviceId,
      deviceName: deviceName,
      devicePlatform: devicePlatform,
    );

    return _remoteDatasource.register(request: request);
  }

  @override
  Future<void> logout() async {
    try {
      await _remoteDatasource.logout();
    } finally {
      await _localDatasource.clearSession();
    }
  }

  @override
  Future<AuthTokens> refreshSession() async {
    final refreshToken = await _localDatasource.getRefreshToken();

    if (refreshToken == null || refreshToken.trim().isEmpty) {
      await _localDatasource.clearSession();
      throw StateError('Hakuna refresh token inayopatikana.');
    }

    try {
      final tokens = await _remoteDatasource.refreshSession(
        refreshToken: refreshToken,
      );

      await _localDatasource.saveRefreshedTokens(tokens);

      return tokens;
    } catch (_) {
      await _localDatasource.clearSession();
      rethrow;
    }
  }

  @override
  Future<AuthUser?> getCurrentUser({bool forceRefresh = false}) async {
    // hasSession ni Future<bool> getter, si method.
    final hasSession = await _localDatasource.hasSession;

    if (!hasSession) {
      return null;
    }

    if (!forceRefresh) {
      final cachedUser = await _localDatasource.getCachedUser();

      if (cachedUser != null) {
        return cachedUser;
      }
    }

    try {
      final remoteUser = await _remoteDatasource.getCurrentUser();

      await _localDatasource.saveUser(remoteUser);

      return remoteUser;
    } catch (_) {
      final cachedUser = await _localDatasource.getCachedUser();

      if (cachedUser != null) {
        return cachedUser;
      }

      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> forgotPassword({
    required Map<String, dynamic> payload,
  }) {
    return _remoteDatasource.forgotPassword(payload: payload);
  }

  @override
  Future<Map<String, dynamic>> resetPassword({
    required Map<String, dynamic> payload,
  }) {
    return _remoteDatasource.resetPassword(payload: payload);
  }

  @override
  Future<Map<String, dynamic>> changePassword({
    required Map<String, dynamic> payload,
  }) {
    return _remoteDatasource.changePassword(payload: payload);
  }
}
