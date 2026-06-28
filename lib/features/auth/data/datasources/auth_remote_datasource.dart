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
  Future<UserModel> updateProfile({
    required String fullName,
    String? avatarUrl,
  });
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<void> resendVerificationCode(String email);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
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

  @override
  Future<UserModel> updateProfile({
    required String fullName,
    String? avatarUrl,
  }) async {
    try {
      final response = await apiClient.put(
        ApiConstants.userProfile,
        data: {
          'fullName': fullName,
          'avatarUrl': avatarUrl,
        },
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return UserModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to update profile',
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.userChangePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] == true) {
        return;
      }

      throw ServerException(
        message: data['message'] ?? 'Failed to change password',
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> resendVerificationCode(String email) async {
    try {
      final response = await apiClient.post(
        ApiConstants.iamResendVerification,
        data: {'email': email},
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to resend verification code',
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      final response = await apiClient.post(
        ApiConstants.iamForgotPassword,
        data: {'email': email},
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to send reset password email',
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final response = await apiClient.post(
        ApiConstants.iamResetPassword,
        data: {
          'email': email,
          'code': code,
          'newPassword': newPassword,
        },
      );

      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        throw ServerException(
          message: data['message'] ?? 'Failed to reset password',
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
