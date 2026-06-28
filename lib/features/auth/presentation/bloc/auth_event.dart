import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  const LoginEvent({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class RegisterEvent extends AuthEvent {
  final String email;
  final String password;
  final String fullName;

  const RegisterEvent({
    required this.email,
    required this.password,
    required this.fullName,
  });

  @override
  List<Object?> get props => [email, password, fullName];
}

class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}

class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
}

class GetCurrentUserEvent extends AuthEvent {
  const GetCurrentUserEvent();
}

class UpdateProfileEvent extends AuthEvent {
  final String fullName;
  final String? avatarUrl;

  const UpdateProfileEvent({
    required this.fullName,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [fullName, avatarUrl];
}

class ResetProfileStatusEvent extends AuthEvent {
  const ResetProfileStatusEvent();
}

class ChangePasswordEvent extends AuthEvent {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordEvent({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class ResetPasswordStatusEvent extends AuthEvent {
  const ResetPasswordStatusEvent();
}

// ============ IAM Events ============

class ResendVerificationEvent extends AuthEvent {
  final String email;

  const ResendVerificationEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class ForgotPasswordEvent extends AuthEvent {
  final String email;

  const ForgotPasswordEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class ResetPasswordEvent extends AuthEvent {
  final String email;
  final String code;
  final String newPassword;

  const ResetPasswordEvent({
    required this.email,
    required this.code,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [email, code, newPassword];
}

class ResetIamStatusEvent extends AuthEvent {
  const ResetIamStatusEvent();
}
