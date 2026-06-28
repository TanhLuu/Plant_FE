import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/resend_verification_usecase.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../data/datasources/auth_local_datasource.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final UpdateProfileUseCase updateProfileUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final ResendVerificationUseCase resendVerificationUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final AuthLocalDataSource localDataSource;

  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required this.updateProfileUseCase,
    required this.changePasswordUseCase,
    required this.resendVerificationUseCase,
    required this.forgotPasswordUseCase,
    required this.resetPasswordUseCase,
    required this.localDataSource,
  }) : super(const AuthState()) {
    on<LoginEvent>(_onLogin);
    on<RegisterEvent>(_onRegister);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<GetCurrentUserEvent>(_onGetCurrentUser);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<ResetProfileStatusEvent>(_onResetProfileStatus);
    on<ChangePasswordEvent>(_onChangePassword);
    on<ResetPasswordStatusEvent>(_onResetPasswordStatus);
    on<ResendVerificationEvent>(_onResendVerification);
    on<ForgotPasswordEvent>(_onForgotPassword);
    on<ResetPasswordEvent>(_onResetPassword);
    on<ResetIamStatusEvent>(_onResetIamStatus);
  }

  Future<void> _onLogin(
    LoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    final result = await loginUseCase(
      email: event.email,
      password: event.password,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (loginResult) {
        final user = loginResult.user;
        if (user != null) {
          emit(state.copyWith(
            status: AuthStatus.authenticated,
            userRole: user.role,
            userId: user.id,
            user: user,
          ));
        } else {
          emit(state.copyWith(
            status: AuthStatus.authenticated,
          ));
        }
      },
    );
  }

  Future<void> _onRegister(
    RegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    final result = await registerUseCase(
      email: event.email,
      password: event.password,
      fullName: event.fullName,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (registerResult) => emit(
        state.copyWith(status: AuthStatus.unauthenticated),
      ),
    );
  }

  Future<void> _onLogout(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    await logoutUseCase();

    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    final isLoggedIn = await localDataSource.isLoggedIn();

    if (isLoggedIn) {
      final userRole = await localDataSource.getUserRole();
      final userId = await localDataSource.getUserId();

      emit(state.copyWith(
        status: AuthStatus.authenticated,
        userRole: userRole,
        userId: userId,
      ));

      // Fetch latest user details from remote in background
      final result = await getCurrentUserUseCase();
      result.fold(
        (failure) {
          // If session expired or unauthorized on the backend, trigger logout
          if (failure.message.contains('Session expired') ||
              failure.message.contains('Unauthorized')) {
            add(const LogoutEvent());
          }
        },
        (user) {
          emit(state.copyWith(
            status: AuthStatus.authenticated,
            userRole: user.role,
            userId: user.id,
            user: user,
          ));
        },
      );
    } else {
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onGetCurrentUser(
    GetCurrentUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    final result = await getCurrentUserUseCase();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
        ),
      ),
      (user) => emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          userRole: user.role,
          userId: user.id,
          user: user,
        ),
      ),
    );
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(profileStatus: ProfileStatus.updating));

    final result = await updateProfileUseCase(
      fullName: event.fullName,
      avatarUrl: event.avatarUrl,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          profileStatus: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (updatedUser) => emit(
        state.copyWith(
          profileStatus: ProfileStatus.success,
          user: updatedUser,
        ),
      ),
    );
  }

  void _onResetProfileStatus(
    ResetProfileStatusEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(profileStatus: ProfileStatus.initial));
  }

  Future<void> _onChangePassword(
    ChangePasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(passwordStatus: PasswordStatus.updating));

    final result = await changePasswordUseCase(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          passwordStatus: PasswordStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          passwordStatus: PasswordStatus.success,
        ),
      ),
    );
  }

  void _onResetPasswordStatus(
    ResetPasswordStatusEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(passwordStatus: PasswordStatus.initial));
  }

  Future<void> _onResendVerification(
    ResendVerificationEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(iamStatus: IamStatus.loading));

    final result = await resendVerificationUseCase(event.email);

    result.fold(
      (failure) => emit(
        state.copyWith(
          iamStatus: IamStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          iamStatus: IamStatus.success,
          pendingEmail: event.email,
        ),
      ),
    );
  }

  Future<void> _onForgotPassword(
    ForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(iamStatus: IamStatus.loading));

    final result = await forgotPasswordUseCase(event.email);

    result.fold(
      (failure) => emit(
        state.copyWith(
          iamStatus: IamStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          iamStatus: IamStatus.success,
          pendingEmail: event.email,
        ),
      ),
    );
  }

  Future<void> _onResetPassword(
    ResetPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(iamStatus: IamStatus.loading));

    final result = await resetPasswordUseCase(
      email: event.email,
      code: event.code,
      newPassword: event.newPassword,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          iamStatus: IamStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          iamStatus: IamStatus.success,
          pendingEmail: event.email,
        ),
      ),
    );
  }

  void _onResetIamStatus(
    ResetIamStatusEvent event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(iamStatus: IamStatus.initial, pendingEmail: null));
  }
}
