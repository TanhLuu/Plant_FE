import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:plant_care_flutter/core/constants/role_constants.dart';
import 'package:plant_care_flutter/core/errors/failures.dart';
import 'package:plant_care_flutter/features/auth/data/models/auth_models.dart';
import 'package:plant_care_flutter/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:plant_care_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/login_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/register_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/logout_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/update_profile_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/resend_verification_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:plant_care_flutter/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:plant_care_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:plant_care_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:plant_care_flutter/features/auth/presentation/bloc/auth_state.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}
class MockRegisterUseCase extends Mock implements RegisterUseCase {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}
class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}
class MockUpdateProfileUseCase extends Mock implements UpdateProfileUseCase {}
class MockChangePasswordUseCase extends Mock implements ChangePasswordUseCase {}
class MockResendVerificationUseCase extends Mock implements ResendVerificationUseCase {}
class MockForgotPasswordUseCase extends Mock implements ForgotPasswordUseCase {}
class MockResetPasswordUseCase extends Mock implements ResetPasswordUseCase {}
class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

void main() {
  late AuthBloc bloc;
  late MockLoginUseCase mockLoginUseCase;
  late MockRegisterUseCase mockRegisterUseCase;
  late MockLogoutUseCase mockLogoutUseCase;
  late MockGetCurrentUserUseCase mockGetCurrentUserUseCase;
  late MockUpdateProfileUseCase mockUpdateProfileUseCase;
  late MockChangePasswordUseCase mockChangePasswordUseCase;
  late MockResendVerificationUseCase mockResendVerificationUseCase;
  late MockForgotPasswordUseCase mockForgotPasswordUseCase;
  late MockResetPasswordUseCase mockResetPasswordUseCase;
  late MockAuthLocalDataSource mockLocalDataSource;

  final testUser = UserModel(
    id: 1,
    email: 'test@example.com',
    fullName: 'Test User',
    role: UserRole.user,
    createdAt: DateTime(2024, 1, 1),
  );

  final testLoginResult = LoginResponseModel(
    accessToken: 'test_token',
    refreshToken: 'refresh_token',
    expiresIn: 3600,
    user: testUser,
  );

  final testRegisterResult = RegisterResponseModel(
    id: 1,
    email: 'test@example.com',
    fullName: 'Test User',
    role: UserRole.user,
  );

  setUpAll(() {
    // Register fallback values for mocktail
  });

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockRegisterUseCase = MockRegisterUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    mockGetCurrentUserUseCase = MockGetCurrentUserUseCase();
    mockUpdateProfileUseCase = MockUpdateProfileUseCase();
    mockChangePasswordUseCase = MockChangePasswordUseCase();
    mockResendVerificationUseCase = MockResendVerificationUseCase();
    mockForgotPasswordUseCase = MockForgotPasswordUseCase();
    mockResetPasswordUseCase = MockResetPasswordUseCase();
    mockLocalDataSource = MockAuthLocalDataSource();

    bloc = AuthBloc(
      loginUseCase: mockLoginUseCase,
      registerUseCase: mockRegisterUseCase,
      logoutUseCase: mockLogoutUseCase,
      getCurrentUserUseCase: mockGetCurrentUserUseCase,
      updateProfileUseCase: mockUpdateProfileUseCase,
      changePasswordUseCase: mockChangePasswordUseCase,
      resendVerificationUseCase: mockResendVerificationUseCase,
      forgotPasswordUseCase: mockForgotPasswordUseCase,
      resetPasswordUseCase: mockResetPasswordUseCase,
      localDataSource: mockLocalDataSource,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('AuthBloc', () {
    test('initial state is correct', () {
      expect(bloc.state, const AuthState());
      expect(bloc.state.status, AuthStatus.initial);
    });

    group('LoginEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits loading then authenticated when login succeeds',
        build: () {
          when(() => mockLoginUseCase.call(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => Right(testLoginResult));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoginEvent(
          email: 'test@example.com',
          password: 'password123',
        )),
        expect: () => [
          const AuthState(status: AuthStatus.loading),
          AuthState(
            status: AuthStatus.authenticated,
            userRole: UserRole.user,
            userId: 1,
            user: testUser,
          ),
        ],
        verify: (_) {
          verify(() => mockLoginUseCase.call(
            email: 'test@example.com',
            password: 'password123',
          )).called(1);
        },
      );

      blocTest<AuthBloc, AuthState>(
        'emits loading then error when login fails',
        build: () {
          when(() => mockLoginUseCase.call(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => const Left(AuthFailure('Invalid credentials')));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoginEvent(
          email: 'wrong@example.com',
          password: 'wrongpassword',
        )),
        expect: () => [
          const AuthState(status: AuthStatus.loading),
          const AuthState(
            status: AuthStatus.error,
            errorMessage: 'Invalid credentials',
          ),
        ],
      );
    });

    group('RegisterEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits loading then unauthenticated when registration succeeds',
        build: () {
          when(() => mockRegisterUseCase.call(
            email: any(named: 'email'),
            password: any(named: 'password'),
            fullName: any(named: 'fullName'),
          )).thenAnswer((_) async => Right(testRegisterResult));
          return bloc;
        },
        act: (bloc) => bloc.add(const RegisterEvent(
          email: 'test@example.com',
          password: 'password123',
          fullName: 'Test User',
        )),
        expect: () => [
          const AuthState(status: AuthStatus.loading),
          const AuthState(status: AuthStatus.unauthenticated),
        ],
      );
    });

    group('LogoutEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits loading then unauthenticated',
        build: () {
          when(() => mockLogoutUseCase.call()).thenAnswer((_) async => const Right(null));
          return bloc;
        },
        act: (bloc) => bloc.add(const LogoutEvent()),
        expect: () => [
          const AuthState(status: AuthStatus.loading),
          const AuthState(status: AuthStatus.unauthenticated),
        ],
        verify: (_) {
          verify(() => mockLogoutUseCase.call()).called(1);
        },
      );
    });

    group('CheckAuthStatusEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits authenticated when user is logged in',
        build: () {
          when(() => mockLocalDataSource.isLoggedIn())
              .thenAnswer((_) async => true);
          when(() => mockLocalDataSource.getUserRole())
              .thenAnswer((_) async => UserRole.user);
          when(() => mockLocalDataSource.getUserId())
              .thenAnswer((_) async => 1);
          when(() => mockGetCurrentUserUseCase.call())
              .thenAnswer((_) async => Right(testUser));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckAuthStatusEvent()),
        expect: () => [
          const AuthState(
            status: AuthStatus.authenticated,
            userRole: UserRole.user,
            userId: 1,
          ),
          AuthState(
            status: AuthStatus.authenticated,
            userRole: UserRole.user,
            userId: 1,
            user: testUser,
          ),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits unauthenticated when user is not logged in',
        build: () {
          when(() => mockLocalDataSource.isLoggedIn())
              .thenAnswer((_) async => false);
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckAuthStatusEvent()),
        expect: () => [
          const AuthState(status: AuthStatus.unauthenticated),
        ],
      );
    });

    group('UpdateProfileEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits updating then success when update succeeds',
        build: () {
          when(() => mockUpdateProfileUseCase.call(
            fullName: any(named: 'fullName'),
            avatarUrl: any(named: 'avatarUrl'),
          )).thenAnswer((_) async => Right(testUser));
          return bloc;
        },
        act: (bloc) => bloc.add(const UpdateProfileEvent(
          fullName: 'Updated Name',
        )),
        expect: () => [
          const AuthState(profileStatus: ProfileStatus.updating),
          AuthState(
            profileStatus: ProfileStatus.success,
            user: testUser,
          ),
        ],
      );

      blocTest<AuthBloc, AuthState>(
        'emits updating then failure when update fails',
        build: () {
          when(() => mockUpdateProfileUseCase.call(
            fullName: any(named: 'fullName'),
            avatarUrl: any(named: 'avatarUrl'),
          )).thenAnswer((_) async => const Left(AuthFailure('Update failed')));
          return bloc;
        },
        act: (bloc) => bloc.add(const UpdateProfileEvent(
          fullName: 'Updated Name',
        )),
        expect: () => [
          const AuthState(profileStatus: ProfileStatus.updating),
          const AuthState(
            profileStatus: ProfileStatus.failure,
            errorMessage: 'Update failed',
          ),
        ],
      );
    });

    group('ChangePasswordEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits updating then success when change succeeds',
        build: () {
          when(() => mockChangePasswordUseCase.call(
            currentPassword: any(named: 'currentPassword'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => const Right(null));
          return bloc;
        },
        act: (bloc) => bloc.add(const ChangePasswordEvent(
          currentPassword: 'old123',
          newPassword: 'new123',
        )),
        expect: () => [
          const AuthState(passwordStatus: PasswordStatus.updating),
          const AuthState(passwordStatus: PasswordStatus.success),
        ],
      );
    });

    group('ForgotPasswordEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits loading then success when forgot password succeeds',
        build: () {
          when(() => mockForgotPasswordUseCase.call(any()))
              .thenAnswer((_) async => const Right(null));
          return bloc;
        },
        act: (bloc) => bloc.add(const ForgotPasswordEvent(email: 'test@example.com')),
        expect: () => [
          const AuthState(iamStatus: IamStatus.loading),
          const AuthState(
            iamStatus: IamStatus.success,
            pendingEmail: 'test@example.com',
          ),
        ],
      );
    });

    group('ResendVerificationEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits loading then success when resend succeeds',
        build: () {
          when(() => mockResendVerificationUseCase.call(any()))
              .thenAnswer((_) async => const Right(null));
          return bloc;
        },
        act: (bloc) => bloc.add(const ResendVerificationEvent(email: 'test@example.com')),
        expect: () => [
          const AuthState(iamStatus: IamStatus.loading),
          const AuthState(
            iamStatus: IamStatus.success,
            pendingEmail: 'test@example.com',
          ),
        ],
      );
    });

    group('GetCurrentUserEvent', () {
      blocTest<AuthBloc, AuthState>(
        'emits authenticated with user when get current user succeeds',
        build: () {
          when(() => mockGetCurrentUserUseCase.call())
              .thenAnswer((_) async => Right(testUser));
          return bloc;
        },
        act: (bloc) => bloc.add(const GetCurrentUserEvent()),
        expect: () => [
          AuthState(
            status: AuthStatus.authenticated,
            userRole: UserRole.user,
            userId: 1,
            user: testUser,
          ),
        ],
      );
    });
  });
}
