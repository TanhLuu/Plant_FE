import '../../../../core/constants/role_constants.dart';
import '../../domain/repositories/auth_repository.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    super.avatarUrl,
    required super.role,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['fullName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      role: UserRole.fromString(json['role'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'avatarUrl': avatarUrl,
      'role': role.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class LoginRequestModel {
  final String email;
  final String password;

  const LoginRequestModel({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class LoginResponseModel extends LoginResult {
  const LoginResponseModel({
    required super.accessToken,
    required super.refreshToken,
    required super.expiresIn,
    super.user,
  });

  factory LoginResponseModel.fromAuthResponse(Map<String, dynamic> json) {
    final accessToken = json['accessToken'] as String;
    final refreshToken = json['refreshToken'] as String;
    final expiresAt = DateTime.parse(json['expiresAt'] as String);

    final expiresInSeconds = expiresAt.difference(DateTime.now()).inSeconds;
    final expiresIn = expiresInSeconds > 0 ? expiresInSeconds : 3600;

    UserModel? user;
    final userJson = json['user'];
    if (userJson != null && userJson is Map<String, dynamic>) {
      user = UserModel.fromJson(userJson);
    }

    return LoginResponseModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresIn: expiresIn,
      user: user,
    );
  }
}

class RegisterRequestModel {
  final String email;
  final String password;
  final String fullName;

  const RegisterRequestModel({
    required this.email,
    required this.password,
    required this.fullName,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'fullName': fullName,
    };
  }
}

class RegisterResponseModel extends RegisterResult {
  const RegisterResponseModel({
    required super.id,
    required super.email,
    required super.fullName,
    required super.role,
    super.accessToken,
    super.refreshToken,
  });

  factory RegisterResponseModel.fromAuthResponse(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    if (userJson == null) {
      throw const FormatException('User data is missing in registration response');
    }

    return RegisterResponseModel(
      id: userJson['id'] as int? ?? 0,
      email: userJson['email'] as String? ?? '',
      fullName: userJson['fullName'] as String? ?? '',
      role: UserRole.fromString(userJson['role'] as String? ?? 'User'),
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
    );
  }
}

// ============ IAM Models ============

class ResendVerificationRequestModel {
  final String email;

  const ResendVerificationRequestModel({required this.email});

  Map<String, dynamic> toJson() => {'email': email};
}

class ForgotPasswordRequestModel {
  final String email;

  const ForgotPasswordRequestModel({required this.email});

  Map<String, dynamic> toJson() => {'email': email};
}

class ResetPasswordRequestModel {
  final String email;
  final String code;
  final String newPassword;

  const ResetPasswordRequestModel({
    required this.email,
    required this.code,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'code': code,
        'newPassword': newPassword,
      };
}
