import '../../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationRemoteDataSource {
  final ApiClient _apiClient;

  NotificationRemoteDataSource(this._apiClient);

  static const String _basePath = '/api/notifications';

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.get<Map<String, dynamic>>(_basePath);
    final list = response.data?['data'] as List<dynamic>? ?? [];
    return list
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<NotificationModel>> getUnreadNotifications() async {
    final response = await _apiClient.get<Map<String, dynamic>>('$_basePath/unread');
    final list = response.data?['data'] as List<dynamic>? ?? [];
    return list
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<int> getUnreadCount() async {
    final response = await _apiClient.get<Map<String, dynamic>>('$_basePath/unread/count');
    final data = response.data?['data'];
    if (data is int) return data;
    if (data is Map<String, dynamic>) {
      final v = data['count'] ?? data['unreadCount'] ?? data['result'];
      if (v is int) return v;
    }
    return 0;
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
