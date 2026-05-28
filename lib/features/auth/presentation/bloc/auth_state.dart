import 'package:equatable/equatable.dart';
import '../../../../core/constants/role_constants.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserRole? userRole;
  final int? userId;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.userRole,
    this.userId,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserRole? userRole,
    int? userId,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      userRole: userRole ?? this.userRole,
      userId: userId ?? this.userId,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, userRole, userId, errorMessage];
}
