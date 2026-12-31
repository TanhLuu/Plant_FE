class ApiConstants {
  /// Gateway address. The default reaches the host machine from an Android emulator;
  /// override it with `--dart-define=API_BASE_URL=https://...`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:52020',
  );
  static const String chatHub = '$baseUrl/hubs/chat';
  static const String notificationHub = '$baseUrl/hubs/notification';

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

  // ============ AI ASSISTANT ENDPOINTS ============
  static const String aiChat = '/api/ai-assistant/chat';
  static const String aiChatClear = '/api/ai-assistant/chat/clear';

  // ============ NOTIFICATION ENDPOINTS ============
  static const String notifications = '/api/notifications';
  static const String notificationsUnread = '/api/notifications/unread';
  static const String notificationsUnreadCount = '/api/notifications/unread/count';
  static String notificationRead(int id) => '/api/notifications/$id/read';
  static const String notificationsReadAll = '/api/notifications/read-all';

  // ============ HEALTH CHECK ============
  static const String health = '/api/health';
}
