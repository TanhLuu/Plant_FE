import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/exceptions.dart';
import '../datasources/auth_local_datasource.dart';
import '../models/auth_models.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login(LoginRequestModel request);
  Future<RegisterResponseModel> register(RegisterRequestModel request);
  Future<UserModel> getCurrentUser();
  Future<void> logout(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;
  final AuthLocalDataSource localDataSource;

  AuthRemoteDataSourceImpl({
    required this.apiClient,
    required this.localDataSource,
  });

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    try {
      final response = await apiClient.post(
        ApiConstants.authLogin,
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final authData = data['data'] as Map<String, dynamic>;
        return LoginResponseModel.fromAuthResponse(authData);
      }

      throw ServerException(
        message: data['message'] ?? 'Login failed',
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<RegisterResponseModel> register(RegisterRequestModel request) async {
    try {
      final response = await apiClient.post(
        ApiConstants.authRegister,
        data: request.toJson(),
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        final authData = data['data'] as Map<String, dynamic>;
        return RegisterResponseModel.fromAuthResponse(authData);
      }

      throw ServerException(
        message: data['message'] ?? 'Registration failed',
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await apiClient.get(ApiConstants.userMe);

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true && data['data'] != null) {
        return UserModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to get user',
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      await apiClient.post(
        ApiConstants.authLogout,
        data: {'refreshToken': refreshToken},
      );
    } catch (_) {
      // Ignore logout errors
    }
  }
}
