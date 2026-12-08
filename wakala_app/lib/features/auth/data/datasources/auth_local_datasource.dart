import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/users_dao.dart';
import '../../../../core/network/secure_session_store.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/user_role.dart';

class AuthLocalDatasource {
  AuthLocalDatasource({required this._usersDao, required this._sessionStore});

  final UsersDao _usersDao;
  final SecureSessionStore _sessionStore;

  Future<void> saveSession({
    required AuthUser user,
    required AuthTokens tokens,
  }) async {
    if (!tokens.hasAccessToken) {
      throw ArgumentError('Access token cannot be empty.');
    }

    // Save the profile first. Tokens are stored only in secure storage.
    await saveUser(user);

    await _sessionStore.saveSession(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      userId: user.id,
    );
  }

  Future<void> saveUser(AuthUser user) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await _usersDao.getById(user.id);

    final createdAt =
        user.createdAt?.millisecondsSinceEpoch ?? existing?.createdAt ?? now;

    final updatedAt = user.updatedAt?.millisecondsSinceEpoch ?? now;

    if (existing == null) {
      await _usersDao.create(
        UsersCompanion.insert(
          id: user.id,
          fullName: user.fullName,
          username: const Value(null),
          phoneNumber: Value(user.phoneNumber),
          email: Value(user.email),
          role: Value(user.role.code),
          status: Value(user.isActive ? 'ACTIVE' : 'INACTIVE'),
          isActive: Value(user.isActive),
          createdAt: createdAt,
          updatedAt: updatedAt,
          syncStatus: const Value('SYNCED'),
        ),
      );

      return;
    }

    await _usersDao.updateUser(
      UsersCompanion(
        id: Value(user.id),
        fullName: Value(user.fullName),
        phoneNumber: Value(user.phoneNumber),
        email: Value(user.email),
        role: Value(user.role.code),
        status: Value(user.isActive ? 'ACTIVE' : 'INACTIVE'),
        isActive: Value(user.isActive),
        updatedAt: Value(updatedAt),
        syncStatus: const Value('SYNCED'),
      ),
    );
  }

  Future<AuthUser?> getCachedUser() async {
    final userId = await _sessionStore.getUserId();

    if (userId == null || userId.trim().isEmpty) {
      return null;
    }

    final row = await _usersDao.getById(userId);

    if (row == null || row.deletedAt != null) {
      return null;
    }

    return AuthUser(
      id: row.id,
      fullName: row.fullName,
      phoneNumber: row.phoneNumber ?? '',
      email: row.email,
      role: UserRole.fromCode(row.role),
      isActive: row.isActive,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  Future<bool> get hasSession => _sessionStore.hasSession;

  Future<String?> getAccessToken() {
    return _sessionStore.getAccessToken();
  }

  Future<String?> getRefreshToken() {
    return _sessionStore.getRefreshToken();
  }

  Future<void> saveRefreshedTokens(AuthTokens tokens) async {
    if (!tokens.hasAccessToken) {
      throw ArgumentError('Access token cannot be empty.');
    }

    await _sessionStore.saveAccessToken(tokens.accessToken);

    final refreshToken = tokens.refreshToken;

    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      await _sessionStore.saveRefreshToken(refreshToken);
    }
  }

  Future<void> clearSession() {
    return _sessionStore.clearSession();
  }
}
