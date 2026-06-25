import '../../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationRemoteDataSource {
  final ApiClient _apiClient;

  NotificationRemoteDataSource(this._apiClient);

  static const String _basePath = '/api/notifications';

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.get<List<dynamic>>(_basePath);
    final data = response.data as List<dynamic>;
    return data.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<NotificationModel>> getUnreadNotifications() async {
    final response = await _apiClient.get<List<dynamic>>('$_basePath/unread');
    final data = response.data as List<dynamic>;
    return data.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<int> getUnreadCount() async {
    final response = await _apiClient.get<Map<String, dynamic>>('$_basePath/unread/count');
    return response.data?['result'] as int? ?? 0;
  }

  Future<void> markAsRead(int id) async {
    await _apiClient.put('$_basePath/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _apiClient.put('$_basePath/read-all');
  }

  Future<void> deleteNotification(int id) async {
    await _apiClient.delete('$_basePath/$id');
  }

  Future<void> deleteAllNotifications() async {
    await _apiClient.delete(_basePath);
  }
}
