import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/notification_model.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../data/datasources/notification_signalr_service.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository _repository;
  final NotificationSignalRService _signalRService;

  NotificationBloc(this._repository, this._signalRService)
      : super(const NotificationState()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<LoadUnreadCount>(_onLoadUnreadCount);
    on<NewNotificationReceived>(_onNewNotificationReceived);
    on<MarkNotificationAsRead>(_onMarkAsRead);
    on<MarkAllNotificationsAsRead>(_onMarkAllAsRead);
    on<DeleteNotification>(_onDeleteNotification);
    on<DeleteAllNotifications>(_onDeleteAllNotifications);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(status: NotificationStatus.loading));
    try {
      final notifications = await _repository.getNotifications();
      final unreadCount = notifications.where((n) => !n.isRead).length;
      emit(state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
        status: NotificationStatus.loaded,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: NotificationStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadUnreadCount(
    LoadUnreadCount event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final count = await _repository.getUnreadCount();
      emit(state.copyWith(unreadCount: count));
    } catch (_) {}
  }

  void _onNewNotificationReceived(
    NewNotificationReceived event,
    Emitter<NotificationState> emit,
  ) {
    final newNotifications = [event.notification, ...state.notifications];
    final newUnreadCount = state.unreadCount + (event.notification.isRead ? 0 : 1);
    emit(state.copyWith(
      notifications: newNotifications,
      unreadCount: newUnreadCount,
    ));
  }

  Future<void> _onMarkAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _repository.markAsRead(event.notificationId);
      final updatedNotifications = state.notifications.map((n) {
        if (n.id == event.notificationId) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();
      final newUnreadCount = updatedNotifications.where((n) => !n.isRead).length;
      emit(state.copyWith(
        notifications: updatedNotifications,
        unreadCount: newUnreadCount,
      ));
    } catch (_) {}
  }

  Future<void> _onMarkAllAsRead(
    MarkAllNotificationsAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _repository.markAllAsRead();
      final updatedNotifications = state.notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      emit(state.copyWith(
        notifications: updatedNotifications,
        unreadCount: 0,
      ));
    } catch (_) {}
  }

  Future<void> _onDeleteNotification(
    DeleteNotification event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _repository.deleteNotification(event.notificationId);
      final notificationToDelete =
          state.notifications.firstWhere((n) => n.id == event.notificationId);
      final updatedNotifications = state.notifications
          .where((n) => n.id != event.notificationId)
          .toList();
      final newUnreadCount = state.unreadCount -
          (notificationToDelete.isRead ? 0 : 1);
      emit(state.copyWith(
        notifications: updatedNotifications,
        unreadCount: newUnreadCount < 0 ? 0 : newUnreadCount,
      ));
    } catch (_) {}
  }

  Future<void> _onDeleteAllNotifications(
    DeleteAllNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _repository.deleteAllNotifications();
      emit(state.copyWith(
        notifications: [],
        unreadCount: 0,
      ));
    } catch (_) {}
  }

  void connectSignalR(String token) {
    _signalRService.onNotificationReceived = (data) {
      try {
        final notification = NotificationModel.fromJson(data);
        add(NewNotificationReceived(notification));
      } catch (_) {}
    };
    _signalRService.connect(token);
  }

  void disconnectSignalR() {
    _signalRService.disconnect();
  }
}
