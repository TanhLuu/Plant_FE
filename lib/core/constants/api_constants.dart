class ApiConstants {
  // For Android emulator, use 10.0.2.2 to access host localhost
  // For physical device, use your actual IP address
  static const String baseUrl = 'http://10.0.2.2:52020';

  // ============ AUTH ENDPOINTS ============
  static const String authLogin = '/api/auth/login';
  static const String authRegister = '/api/auth/register';
  static const String authRefresh = '/api/auth/refresh';
  static const String authLogout = '/api/auth/logout';

  // ============ IAM ENDPOINTS ============
  // Note: These endpoints are routed through /api/auth in IAM service
  static const String iamResendVerification = '/api/auth/resend-verification-code';
  static const String iamForgotPassword = '/api/auth/forgot-password';
  static const String iamResetPassword = '/api/auth/reset-password';

  // ============ USER ENDPOINTS ============
  static const String userMe = '/api/users/me';
  static const String userProfile = '/api/users/profile';
  static const String userChangePassword = '/api/users/change-password';

  // ============ PLANT ENDPOINTS ============
  static const String plants = '/api/plants';
  static String plantById(int id) => '/api/plants/$id';

  // ============ SPECIES ENDPOINTS ============
  static const String species = '/api/species';
  static String speciesById(int id) => '/api/species/$id';

  // ============ CARE ENDPOINTS ============
  static String careLogs(int plantId) => '/api/care/$plantId/logs';
  static String careLogAction(int plantId) => '/api/care/$plantId/log';
  static String careGrowth(int plantId) => '/api/care/$plantId/growth';
  static String careSymptoms(int plantId) => '/api/care/$plantId/symptoms';
  static const String careSymptomsList = '/api/care/symptoms';

  // ============ SYMPTOM ENDPOINTS ============
  static String plantSymptom(int plantId) => '/api/care/$plantId/symptoms';
  static String plantSymptomById(int plantId, int symptomId) => '/api/care/$plantId/symptoms/$symptomId';
  static String symptomById(int id) => '/api/care/symptoms/$id';

  // ============ CONSULTATION ENDPOINTS ============
  static const String consultations = '/api/consultations';
  static String consultationById(int id) => '/api/consultations/$id';

  // ============ EXPERT ENDPOINTS ============
  static const String expertRequests = '/api/expert/requests';
  static String expertAccept(int id) => '/api/expert/$id/accept';
  static String expertComplete(int id) => '/api/expert/$id/complete';

  // ============ AI ANALYSIS ENDPOINTS ============
  static String aiAnalyze(int plantId) => '/api/ai-analysis/plant/$plantId/analyze';
  static String aiLatest(int plantId) => '/api/ai-analysis/plant/$plantId/latest';
  static String aiHistory(int plantId) => '/api/ai-analysis/plant/$plantId/history';

  // ============ AI ASSISTANT ENDPOINTS ============
  static const String aiStats = '/api/ai-assistant/stats';
  static const String aiSchedule = '/api/ai-assistant/schedule';
  static const String aiChat = '/api/ai-assistant/chat';
  static const String aiChatClear = '/api/ai-assistant/chat/clear';

  // ============ NOTIFICATION ENDPOINTS ============
  static const String notifications = '/api/notifications';
  static const String notificationsUnread = '/api/notifications/unread';
  static const String notificationsUnreadCount = '/api/notifications/unread/count';
  static String notificationRead(int id) => '/api/notifications/$id/read';
  static const String notificationsReadAll = '/api/notifications/read-all';

  // ============ DASHBOARD ENDPOINTS ============
  static const String dashboardUser = '/api/dashboard/user';
  static const String dashboardAdmin = '/api/admin/stats';

  // ============ ADMIN ENDPOINTS ============
  static String adminStats() => '/api/admin/stats';
  static String adminConsultations() => '/api/admin/consultations';
  static String adminConsultationsPendingCount() => '/api/admin/consultations/pending/count';
  static String adminUsers() => '/api/admin/users';
  static String adminUserById(int id) => '/api/admin/users/$id';
  static String adminPromoteToExpert(int id) => '/api/admin/users/$id/promote';
  static String adminExperts() => '/api/admin/experts';

  // ============ EXPERT COMPATIBILITY ENDPOINTS ============
  static String expertConsultationsPending() => '/api/expert/requests';
  static String expertConsultations() => '/api/expert/requests';
  static String expertConsultationById(int id) => '/api/consultations/$id';
  static String expertAssignConsultation(int id) => '/api/expert/$id/accept';
  static String expertRespondConsultation(int id) => '/api/expert/$id/complete';
  static String expertConsultationsPendingCount() => '/api/expert/requests/pending/count';

  // ============ HEALTH CHECK ============
  static const String health = '/api/health';
}
