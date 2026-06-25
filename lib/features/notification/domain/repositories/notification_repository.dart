import '../../data/datasources/notification_remote_datasource.dart';
import '../../data/models/notification_model.dart';

class NotificationRepository {
  final NotificationRemoteDataSource _remoteDataSource;

  NotificationRepository(this._remoteDataSource);

  Future<List<NotificationModel>> getNotifications() =>
      _remoteDataSource.getNotifications();

  Future<List<NotificationModel>> getUnreadNotifications() =>
      _remoteDataSource.getUnreadNotifications();

  Future<int> getUnreadCount() => _remoteDataSource.getUnreadCount();

  Future<void> markAsRead(int id) => _remoteDataSource.markAsRead(id);

  Future<void> markAllAsRead() => _remoteDataSource.markAllAsRead();

  Future<void> deleteNotification(int id) =>
      _remoteDataSource.deleteNotification(id);

  Future<void> deleteAllNotifications() =>
      _remoteDataSource.deleteAllNotifications();
}
