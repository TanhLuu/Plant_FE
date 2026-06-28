import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/constants/role_constants.dart';

abstract class AuthRepository {
  Future<Either<Failure, LoginResult>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, RegisterResult>> register({
    required String email,
    required String password,
    required String fullName,
  });

  Future<Either<Failure, User>> getCurrentUser();

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, User>> updateProfile({
    required String fullName,
    String? avatarUrl,
  });

  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Either<Failure, void>> resendVerificationCode(String email);
  Future<Either<Failure, void>> forgotPassword(String email);
  Future<Either<Failure, void>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}

class LoginResult {
  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final User? user;

  const LoginResult({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    this.user,
  });
}

class RegisterResult {
  final int id;
  final String email;
  final String fullName;
  final UserRole role;
  final String? accessToken;
  final String? refreshToken;

  const RegisterResult({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.accessToken,
    this.refreshToken,
  });
}

class User {
  final int id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final UserRole role;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    required this.role,
    required this.createdAt,
  });
}
