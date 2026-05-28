import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/role_constants.dart';
import '../../../../core/errors/exceptions.dart';

abstract class AuthLocalDataSource {
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveUserRole(UserRole role);
  Future<UserRole?> getUserRole();
  Future<void> saveUserId(int userId);
  Future<int?> getUserId();
  Future<void> clearAll();
  Future<bool> isLoggedIn();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;

  AuthLocalDataSourceImpl({required this.secureStorage});

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await Future.wait([
        secureStorage.write(
          key: AppConstants.accessTokenKey,
          value: accessToken,
        ),
        secureStorage.write(
          key: AppConstants.refreshTokenKey,
          value: refreshToken,
        ),
      ]);
    } catch (e) {
      throw CacheException('Failed to save tokens');
    }
  }

  @override
  Future<String?> getAccessToken() async {
    try {
      return await secureStorage.read(key: AppConstants.accessTokenKey);
    } catch (e) {
      throw CacheException('Failed to read access token');
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      return await secureStorage.read(key: AppConstants.refreshTokenKey);
    } catch (e) {
      throw CacheException('Failed to read refresh token');
    }
  }

  @override
  Future<void> saveUserRole(UserRole role) async {
    try {
      await secureStorage.write(
        key: AppConstants.userRoleKey,
        value: role.value.toString(),
      );
    } catch (e) {
      throw CacheException('Failed to save user role');
    }
  }

  @override
  Future<UserRole?> getUserRole() async {
    try {
      final value = await secureStorage.read(key: AppConstants.userRoleKey);
      if (value == null) return null;
      return UserRole.fromValue(int.parse(value));
    } catch (e) {
      throw CacheException('Failed to read user role');
    }
  }

  @override
  Future<void> saveUserId(int userId) async {
    try {
      await secureStorage.write(
        key: AppConstants.userIdKey,
        value: userId.toString(),
      );
    } catch (e) {
      throw CacheException('Failed to save user ID');
    }
  }

  @override
  Future<int?> getUserId() async {
    try {
      final value = await secureStorage.read(key: AppConstants.userIdKey);
      if (value == null) return null;
      return int.parse(value);
    } catch (e) {
      throw CacheException('Failed to read user ID');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await Future.wait([
        secureStorage.delete(key: AppConstants.accessTokenKey),
        secureStorage.delete(key: AppConstants.refreshTokenKey),
        secureStorage.delete(key: AppConstants.userRoleKey),
        secureStorage.delete(key: AppConstants.userIdKey),
      ]);
    } catch (e) {
      throw CacheException('Failed to clear storage');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }
}
