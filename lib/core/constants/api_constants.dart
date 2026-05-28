import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5034';
    }
    // Android emulator uses 10.0.2.2 to reach host machine's localhost
    // iOS simulator and physical devices use the machine's actual IP address
    return 'http://10.0.2.2:5034';
  }

  // Auth endpoints
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';

  // User endpoints
  static const String userMe = '/api/users/me';
  static const String updateProfile = '/api/users/profile';
  static const String changePassword = '/api/users/change-password';

  // Plant endpoints
  static const String plants = '/api/plants';

  // Species endpoints
  static const String species = '/api/species';

  // Care endpoints
  static const String care = '/api/care';

  // AI endpoints
  static const String aiAssistant = '/api/ai-assistant';
  static const String aiAnalysis = '/api/aianalysis';

  // Notification endpoints
  static const String notifications = '/api/notifications';

  // Dashboard endpoints
  static const String dashboardUser = '/api/dashboard/user';
  static const String dashboardAdmin = '/api/dashboard/admin';

  // Consultation endpoints
  static const String consultation = '/api/consultation';

  // Expert endpoints
  static const String expert = '/api/expert';

  // Admin endpoints
  static const String admin = '/api/admin';
}
