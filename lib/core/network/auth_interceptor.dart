import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';

/// Adds the access token to requests and renews it when it has expired.
class AuthInterceptor extends Interceptor {
  static const _retried = 'retried';

  final Dio dio;
  final FlutterSecureStorage secureStorage;

  Future<String?>? _refreshing;

  AuthInterceptor({
    required this.dio,
    required this.secureStorage,
  });

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    const withoutToken = [
      ApiConstants.authLogin,
      ApiConstants.authRegister,
      ApiConstants.authRefresh,
    ];

    if (!withoutToken.contains(options.path)) {
      final token = await secureStorage.read(key: AppConstants.accessTokenKey);
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final canRetry = err.response?.statusCode == 401 &&
        !request.path.contains('/auth/') &&
        request.extra[_retried] != true;
    if (!canRetry) return handler.next(err);

    final token = await _refreshAccessToken();
    if (token == null) return handler.next(err);

    request.extra[_retried] = true;
    request.headers['Authorization'] = 'Bearer $token';
    try {
      handler.resolve(await dio.fetch(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// A refresh token works once, so requests that fail together share one refresh.
  Future<String?> _refreshAccessToken() {
    return _refreshing ??=
        _requestNewTokens().whenComplete(() => _refreshing = null);
  }

  Future<String?> _requestNewTokens() async {
    final refreshToken =
        await secureStorage.read(key: AppConstants.refreshTokenKey);
    if (refreshToken == null) return null;

    try {
      final response = await dio.post(
        ApiConstants.authRefresh,
        data: {'refreshToken': refreshToken},
      );
      final tokens = response.data['data'] as Map<String, dynamic>;
      final accessToken = tokens['accessToken'] as String;

      await secureStorage.write(
        key: AppConstants.accessTokenKey,
        value: accessToken,
      );
      await secureStorage.write(
        key: AppConstants.refreshTokenKey,
        value: tokens['refreshToken'] as String,
      );
      return accessToken;
    } on DioException catch (e) {
      // Only a refusal ends the session; a lost connection does not.
      final status = e.response?.statusCode;
      if (status == 400 || status == 401) {
        await secureStorage.delete(key: AppConstants.accessTokenKey);
        await secureStorage.delete(key: AppConstants.refreshTokenKey);
      }
      return null;
    }
  }
}
