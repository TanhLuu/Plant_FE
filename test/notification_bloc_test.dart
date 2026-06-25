import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plant_care_flutter/features/notification/data/models/notification_model.dart';
import 'package:plant_care_flutter/features/notification/domain/repositories/notification_repository.dart';
import 'package:plant_care_flutter/features/notification/data/datasources/notification_signalr_service.dart';
import 'package:plant_care_flutter/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:plant_care_flutter/features/notification/presentation/bloc/notification_event.dart';
import 'package:plant_care_flutter/features/notification/presentation/bloc/notification_state.dart';

class MockNotificationRepository extends Mock implements NotificationRepository {}

class MockNotificationSignalRService extends Mock
    implements NotificationSignalRService {}

void main() {
  late NotificationBloc bloc;
  late MockNotificationRepository mockRepository;
  late MockNotificationSignalRService mockSignalRService;

  final testNotifications = [
    NotificationModel(
      id: 1,
      userId: 1,
      title: 'Test Notification 1',
      message: 'Test message 1',
      isRead: false,
      createdAt: DateTime(2024, 1, 1),
    ),
    NotificationModel(
      id: 2,
      userId: 1,
      title: 'Test Notification 2',
      message: 'Test message 2',
      isRead: true,
      createdAt: DateTime(2024, 1, 2),
    ),
  ];

  setUp(() {
    mockRepository = MockNotificationRepository();
    mockSignalRService = MockNotificationSignalRService();
    bloc = NotificationBloc(mockRepository, mockSignalRService);
  });

  tearDown(() {
    bloc.close();
  });

  group('NotificationBloc', () {
    test('initial state is NotificationState with empty notifications', () {
      expect(bloc.state, const NotificationState());
      expect(bloc.state.notifications, isEmpty);
      expect(bloc.state.unreadCount, 0);
      expect(bloc.state.status, NotificationStatus.initial);
    });

    group('LoadNotifications', () {
      blocTest<NotificationBloc, NotificationState>(
        'emits loading then loaded when successful',
        build: () {
          when(() => mockRepository.getNotifications())
              .thenAnswer((_) async => testNotifications);
          return bloc;
        },
        act: (bloc) => bloc.add(LoadNotifications()),
        expect: () => [
          isA<NotificationState>()
              .having((s) => s.status, 'status', NotificationStatus.loading),
          isA<NotificationState>()
              .having((s) => s.status, 'status', NotificationStatus.loaded)
              .having((s) => s.notifications.length, 'notifications length', 2)
              .having((s) => s.unreadCount, 'unreadCount', 1),
        ],
        verify: (_) {
          verify(() => mockRepository.getNotifications()).called(1);
        },
      );

      blocTest<NotificationBloc, NotificationState>(
        'emits loading then error when fails',
        build: () {
          when(() => mockRepository.getNotifications())
              .thenThrow(Exception('Network error'));
          return bloc;
        },
        act: (bloc) => bloc.add(LoadNotifications()),
        expect: () => [
          isA<NotificationState>()
              .having((s) => s.status, 'status', NotificationStatus.loading),
          isA<NotificationState>()
              .having((s) => s.status, 'status', NotificationStatus.error),
        ],
      );
    });

    group('MarkNotificationAsRead', () {
      blocTest<NotificationBloc, NotificationState>(
        'calls repository and updates state',
        seed: () => NotificationState(
          status: NotificationStatus.loaded,
          notifications: testNotifications,
          unreadCount: 1,
        ),
        build: () {
          when(() => mockRepository.markAsRead(1))
              .thenAnswer((_) async {});
          return bloc;
        },
        act: (bloc) => bloc.add(const MarkNotificationAsRead(1)),
        verify: (_) {
          verify(() => mockRepository.markAsRead(1)).called(1);
        },
      );
    });

    group('MarkAllNotificationsAsRead', () {
      blocTest<NotificationBloc, NotificationState>(
        'calls repository markAllAsRead',
        seed: () => NotificationState(
          status: NotificationStatus.loaded,
          notifications: testNotifications,
          unreadCount: 1,
        ),
        build: () {
          when(() => mockRepository.markAllAsRead())
              .thenAnswer((_) async {});
          return bloc;
        },
        act: (bloc) => bloc.add(MarkAllNotificationsAsRead()),
        verify: (_) {
          verify(() => mockRepository.markAllAsRead()).called(1);
        },
      );
    });

    group('DeleteNotification', () {
      blocTest<NotificationBloc, NotificationState>(
        'calls repository deleteNotification',
        seed: () => NotificationState(
          status: NotificationStatus.loaded,
          notifications: testNotifications,
          unreadCount: 1,
        ),
        build: () {
          when(() => mockRepository.deleteNotification(1))
              .thenAnswer((_) async {});
          return bloc;
        },
        act: (bloc) => bloc.add(const DeleteNotification(1)),
        verify: (_) {
          verify(() => mockRepository.deleteNotification(1)).called(1);
        },
      );
    });

    group('DeleteAllNotifications', () {
      blocTest<NotificationBloc, NotificationState>(
        'calls repository deleteAllNotifications',
        seed: () => NotificationState(
          status: NotificationStatus.loaded,
          notifications: testNotifications,
          unreadCount: 1,
        ),
        build: () {
          when(() => mockRepository.deleteAllNotifications())
              .thenAnswer((_) async {});
          return bloc;
        },
        act: (bloc) => bloc.add(DeleteAllNotifications()),
        verify: (_) {
          verify(() => mockRepository.deleteAllNotifications()).called(1);
        },
      );
    });

    group('NewNotificationReceived', () {
      blocTest<NotificationBloc, NotificationState>(
        'adds new notification to list',
        seed: () => NotificationState(
          status: NotificationStatus.loaded,
          notifications: testNotifications,
          unreadCount: 1,
        ),
        build: () => bloc,
        act: (bloc) => bloc.add(NewNotificationReceived(
          NotificationModel(
            id: 3,
            userId: 1,
            title: 'New Notification',
            message: 'New message',
            isRead: false,
            createdAt: DateTime.now(),
          ),
        )),
        expect: () => [
          isA<NotificationState>()
              .having((s) => s.notifications.length, 'length', 3)
              .having((s) => s.unreadCount, 'unreadCount', 2),
        ],
      );
    });

    group('LoadUnreadCount', () {
      blocTest<NotificationBloc, NotificationState>(
        'updates unread count',
        build: () {
          when(() => mockRepository.getUnreadCount())
              .thenAnswer((_) async => 5);
          return bloc;
        },
        act: (bloc) => bloc.add(LoadUnreadCount()),
        expect: () => [
          isA<NotificationState>().having((s) => s.unreadCount, 'unreadCount', 5),
        ],
      );
    });
  });
}
