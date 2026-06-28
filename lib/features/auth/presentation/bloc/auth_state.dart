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

enum IamStatus {
  initial,
  loading,
  success,
  error,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserRole? userRole;
  final int? userId;
  final User? user;
  final ProfileStatus profileStatus;
  final PasswordStatus passwordStatus;
  final IamStatus iamStatus;
  final String? pendingEmail;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.userRole,
    this.userId,
    this.user,
    this.profileStatus = ProfileStatus.initial,
    this.passwordStatus = PasswordStatus.initial,
    this.iamStatus = IamStatus.initial,
    this.pendingEmail,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserRole? userRole,
    int? userId,
    User? user,
    ProfileStatus? profileStatus,
    PasswordStatus? passwordStatus,
    IamStatus? iamStatus,
    String? pendingEmail,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      userRole: userRole ?? this.userRole,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      profileStatus: profileStatus ?? this.profileStatus,
      passwordStatus: passwordStatus ?? this.passwordStatus,
      iamStatus: iamStatus ?? this.iamStatus,
      pendingEmail: pendingEmail ?? this.pendingEmail,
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
        iamStatus,
        pendingEmail,
        errorMessage,
      ];
}
