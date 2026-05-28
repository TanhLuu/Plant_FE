import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/role_constants.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/home/presentation/pages/user_home_page.dart';
import '../features/home/presentation/pages/expert_home_page.dart';
import '../features/home/presentation/pages/admin_home_page.dart';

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

      // If not authenticated and not on login or register page, redirect to login
      if (!isAuthenticated && !isLoggingIn && !isRegistering) {
        return '/login';
      }

      // If authenticated and on login or register page, redirect based on role
      if (isAuthenticated && (isLoggingIn || isRegistering)) {
        return _getHomeRoute(authState.userRole);
      }

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      // Home routes - User
      GoRoute(
        path: '/user/home',
        builder: (context, state) => const UserHomePage(),
      ),

      // Home routes - Expert
      GoRoute(
        path: '/expert/home',
        builder: (context, state) => const ExpertHomePage(),
      ),

      // Home routes - Admin
      GoRoute(
        path: '/admin/home',
        builder: (context, state) => const AdminHomePage(),
      ),
    ],
  );

  String _getHomeRoute(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return '/admin/home';
      case UserRole.expert:
        return '/expert/home';
      case UserRole.user:
      default:
        return '/user/home';
    }
  }
}

// Helper class to refresh GoRouter when auth state changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.listen((_) {
      notifyListeners();
    });
  }
}
