import '../data/datasources/notification_signalr_service.dart';
import '../presentation/bloc/notification_bloc.dart';
import '../presentation/bloc/notification_event.dart';

class NotificationServiceManager {
  final NotificationBloc _notificationBloc;
  final NotificationSignalRService _signalRService;

  NotificationServiceManager(this._notificationBloc, this._signalRService);

  void connectWhenLoggedIn(String token) {
    _signalRService.onNotificationReceived = (data) {
      try {
        final notification = _parseNotification(data);
        if (notification != null) {
          _notificationBloc.add(NewNotificationReceived(notification));
        }
      } catch (_) {}
    };
    _signalRService.connect(token);
  }

  void disconnectWhenLoggedOut() {
    _signalRService.disconnect();
  }

  void loadInitialNotifications() {
    _notificationBloc.add(LoadNotifications());
  }

  dynamic _parseNotification(Map<String, dynamic> data) {
    // Import model
    return _NotificationModelFromJson(data);
  }
}

class _NotificationModelFromJson {
  final int id;
  final int userId;
  final int? senderId;
  final String title;
  final String message;
  final String? notificationType;
  final String? link;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? relatedEntityType;
  final int? relatedEntityId;

  _NotificationModelFromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        userId = json['userId'] as int,
        senderId = json['senderId'] as int?,
        title = json['title'] as String? ?? '',
        message = json['message'] as String? ?? '',
        notificationType = json['notificationType'] as String?,
        link = json['link'] as String?,
        isRead = json['isRead'] as bool? ?? false,
        createdAt = DateTime.parse(json['createdAt'] as String),
        readAt = json['readAt'] != null ? DateTime.parse(json['readAt'] as String) : null,
        relatedEntityType = json['relatedEntityType'] as String?,
        relatedEntityId = json['relatedEntityId'] as int?;
}
