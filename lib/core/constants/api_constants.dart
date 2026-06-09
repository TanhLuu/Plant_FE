import 'package:flutter/foundation.dart';

class ApiConstants {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5034';
    }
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

  // Growth endpoints
  static String growthLog(int plantId) => '/api/care/plant/$plantId/growth';

  // Symptom endpoints
  static const String symptoms = '/api/care/symptoms';

  // AI Analysis endpoints
  static const String aiAnalyze = '/api/AIAnalysis/plant/{plantId}/analyze';
  static const String aiLatest = '/api/AIAnalysis/plant/{plantId}/latest';
  static const String aiHistory = '/api/AIAnalysis/plant/{plantId}/history';

  // Notification endpoints
  static const String notifications = '/api/notifications';

  // Dashboard endpoints
  static const String dashboardUser = '/api/dashboard/user';
  static const String dashboardAdmin = '/api/dashboard/admin';

  // Consultation endpoints
  static const String consultation = '/api/consultation';

  // Expert endpoints
  static String expertConsultations() => '$expert/consultations';
  static String expertConsultationsPending() => '$expert/consultations/pending';
  static String expertConsultationById(int id) => '$expert/consultations/$id';
  static String expertAssignConsultation(int id) => '$expert/consultations/$id/assign';
  static String expertRespondConsultation(int id) => '$expert/consultations/$id/respond';
  static String expertConsultationsPendingCount() => '$expert/consultations/pending/count';

  // Admin endpoints
  static String adminUsers() => '$admin/users';
  static String adminUserById(int id) => '$admin/users/$id';
  static String adminPromoteToExpert(int id) => '$admin/users/$id/promote-to-expert';
  static String adminExperts() => '$admin/experts';
  static String adminConsultations() => '$admin/consultations';
  static String adminConsultationsPendingCount() => '$admin/consultations/pending/count';
  static String adminStats() => '$admin/stats';
}
