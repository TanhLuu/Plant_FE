import 'package:equatable/equatable.dart';
import '../../../../core/constants/role_constants.dart';
import '../../domain/repositories/auth_repository.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

enum ProfileStatus {
  initial,
  updating,
  success,
  failure,
}

enum PasswordStatus {
  initial,
  updating,
  success,
  failure,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserRole? userRole;
  final int? userId;
  final User? user;
  final ProfileStatus profileStatus;
  final PasswordStatus passwordStatus;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.userRole,
    this.userId,
    this.user,
    this.profileStatus = ProfileStatus.initial,
    this.passwordStatus = PasswordStatus.initial,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserRole? userRole,
    int? userId,
    User? user,
    ProfileStatus? profileStatus,
    PasswordStatus? passwordStatus,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      userRole: userRole ?? this.userRole,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      profileStatus: profileStatus ?? this.profileStatus,
      passwordStatus: passwordStatus ?? this.passwordStatus,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        userRole,
        userId,
        user,
        profileStatus,
        passwordStatus,
        errorMessage,
      ];
}
