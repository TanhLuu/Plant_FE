import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/pages/profile_page.dart';
import '../features/auth/presentation/pages/verify_otp_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/reset_password_page.dart';
import '../features/home/presentation/pages/user_home_page.dart';
import '../features/plants/presentation/bloc/plant_bloc.dart';
import '../features/plants/presentation/pages/plant_list_page.dart';
import '../features/plants/presentation/pages/plant_detail_page.dart';
import '../features/plants/presentation/pages/add_edit_plant_page.dart';
import '../features/ai_assistant/presentation/pages/ai_chat_page.dart';
import '../features/consultation/presentation/pages/consultation_pages.dart';
import '../features/consultation/presentation/bloc/consultation_bloc.dart';
import '../features/consultation/presentation/bloc/consultation_event.dart';
import '../features/notification/presentation/pages/notification_list_page.dart';
import '../features/notification/presentation/bloc/notification_bloc.dart';
import '../features/notification/presentation/bloc/notification_state.dart';

class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final isLoggingIn = state.matchedLocation == '/login';
      final isRegistering = state.matchedLocation == '/register';
      final isVerifyOtp = state.matchedLocation == '/verify-otp';
      final isForgotPassword = state.matchedLocation == '/forgot-password';
      final isResetPassword = state.matchedLocation == '/reset-password';
      final isIamRoute = isVerifyOtp || isForgotPassword || isResetPassword;

      if (!isAuthenticated && !isLoggingIn && !isRegistering && !isIamRoute) {
        return '/login';
      }

      if (isAuthenticated && (isLoggingIn || isRegistering)) {
        return _homeRoute;
      }

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPageMobile(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPageMobile(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final email = extra?['email'] as String? ?? '';
          final isPasswordReset = extra?['isPasswordReset'] as bool? ?? false;
          return VerifyOtpPage(
            email: email,
            isPasswordReset: isPasswordReset,
          );
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final email = extra?['email'] as String? ?? '';
          final code = extra?['code'] as String? ?? '';
          return ResetPasswordPage(email: email, code: code);
        },
      ),

      // Main app with shared PlantBloc
      ShellRoute(
        builder: (context, state, child) {
          return BlocProvider(
            create: (_) => GetIt.I<PlantBloc>(),
            child: MainScaffold(child: child),
          );
        },
        routes: [
          // Home route (mobile app chỉ dành cho role User)
          GoRoute(
            path: '/user/home',
            pageBuilder: (context, state) => NoTransitionPage(
              child: BlocProvider.value(
                value: GetIt.I<NotificationBloc>(),
                child: const UserHomePage(),
              ),
            ),
          ),

          // Plant routes - List
          GoRoute(
            path: '/plants',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PlantListPage(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfilePage(),
            ),
          ),
          GoRoute(
            path: '/consultations',
            pageBuilder: (context, state) => NoTransitionPage(
              child: BlocProvider<ConsultationBloc>(
                create: (_) => GetIt.I<ConsultationBloc>()..add(LoadMyConsultations()),
                child: const ConsultationListPage(),
              ),
            ),
          ),
        ],
      ),

      // Plant routes without bottom nav - still using shared PlantBloc
      GoRoute(
        path: '/plants/add',
        builder: (context, state) => BlocProvider.value(
          value: context.read<PlantBloc>(),
          child: const AddEditPlantPage(),
        ),
      ),
      GoRoute(
        path: '/plants/:id',
        builder: (context, state) {
          final plantId = int.parse(state.pathParameters['id']!);
          return BlocProvider.value(
            value: context.read<PlantBloc>(),
            child: PlantDetailPage(plantId: plantId),
          );
        },
      ),
      GoRoute(
        path: '/plants/:id/edit',
        builder: (context, state) {
          final plantId = int.parse(state.pathParameters['id']!);
          return BlocProvider.value(
            value: context.read<PlantBloc>(),
            child: AddEditPlantPage(plantId: plantId),
          );
        },
      ),

      // AI Chat route
      GoRoute(
        path: '/ai-chat',
        builder: (context, state) => const AIChatPage(),
      ),

      // Notification route
      GoRoute(
        path: '/notifications',
        builder: (context, state) => BlocProvider.value(
          value: GetIt.I<NotificationBloc>(),
          child: const NotificationListPage(),
        ),
      ),
    ],
  );

  static const String _homeRoute = '/user/home';
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.listen((_) {
      notifyListeners();
    });
  }
}

class MainScaffold extends StatelessWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: MainBottomNavBar(
        notificationBloc: GetIt.I<NotificationBloc>(),
      ),
    );
  }
}

class MainBottomNavBar extends StatelessWidget {
  final NotificationBloc notificationBloc;

  const MainBottomNavBar({super.key, required this.notificationBloc});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    int currentIndex = 0;
    if (location.startsWith('/plants')) {
      currentIndex = 1;
    } else if (location.startsWith('/consultations')) {
      currentIndex = 2;
    } else if (location.startsWith('/profile')) {
      currentIndex = 3;
    }

    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.green,
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/user/home');
            break;
          case 1:
            context.go('/plants');
            break;
          case 2:
            context.go('/consultations');
            break;
          case 3:
            context.go('/profile');
            break;
        }
      },
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Trang chủ',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.grass),
          label: 'Cây',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.chat),
          label: 'Tư vấn',
        ),
        BottomNavigationBarItem(
          icon: BlocProvider.value(
            value: notificationBloc,
            child: const _AccountTabIcon(),
          ),
          label: 'Tài khoản',
        ),
      ],
    );
  }
}

class _AccountTabIcon extends StatelessWidget {
  const _AccountTabIcon();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.person),
            if (state.status == NotificationStatus.loaded &&
                state.unreadCount > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    state.unreadCount > 99
                        ? '99+'
                        : state.unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
