import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/role_constants.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../consultation/presentation/bloc/chat_bloc.dart';
import '../../../consultation/presentation/bloc/consultation_bloc.dart';
import '../../../consultation/presentation/bloc/consultation_event.dart';
import '../../../consultation/presentation/pages/consultation_pages.dart';
import '../../../consultation/presentation/pages/expert_chat_page.dart';
import '../../../consultation/domain/repositories/consultation_repository.dart';
import '../../../notification/presentation/bloc/notification_bloc.dart';
import '../../../notification/presentation/bloc/notification_event.dart';
import '../../../notification/presentation/bloc/notification_state.dart';
import '../../../notification/data/models/notification_model.dart';
import '../../../plants/presentation/bloc/plant_bloc.dart';
import '../../../plants/presentation/bloc/plant_event.dart';
import '../../../plants/presentation/bloc/plant_state.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<PlantBloc>();
      if (bloc.state.plants.isEmpty && bloc.state.status != PlantStatus.loading) {
        bloc.add(const GetMyPlantsEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plant Care'),
        actions: [
          IconButton(
            icon: BlocBuilder<NotificationBloc, NotificationState>(
              builder: (context, state) {
                final hasUnread = state.unreadCount > 0;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_outlined),
                    if (hasUnread)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 14,
                            minHeight: 14,
                          ),
                          child: Text(
                            state.unreadCount > 99
                                ? '99+'
                                : state.unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            onPressed: () => _openNotificationsSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(const LogoutEvent());
            },
          ),
        ],
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          return BlocBuilder<PlantBloc, PlantState>(
            builder: (context, plantState) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeCard(context, authState),
                    const SizedBox(height: 24),
                    _buildQuickActions(context),
                    const SizedBox(height: 24),
                    _buildPlantsOverview(context, plantState),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, AuthState authState) {
    final user = authState.user;
    final displayName = user?.fullName ?? 'Người dùng';
    final avatarUrl = user?.avatarUrl;
    final roleName = user?.role == UserRole.admin
        ? 'Quản trị viên'
        : (user?.role == UserRole.expert ? 'Chuyên gia' : 'Người dùng');

    ImageProvider? getAvatarImage(String? url) {
      if (url == null || url.trim().isEmpty) return null;
      final trimmed = url.trim();
      if (trimmed.startsWith('data:image/') && trimmed.contains(';base64,')) {
        try {
          final base64String = trimmed.split(';base64,').last;
          return MemoryImage(base64Decode(base64String));
        } catch (_) {
          return null;
        }
      }
      return NetworkImage(trimmed);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.green.shade100,
              backgroundImage: getAvatarImage(avatarUrl),
              child: avatarUrl == null || avatarUrl.isEmpty
                  ? Icon(
                      Icons.person,
                      size: 35,
                      color: Colors.green.shade700,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Xin chào, $displayName!',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Vai trò: $roleName',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thao tác nhanh',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            _buildActionCard(
              context,
              icon: Icons.chat,
              title: 'Tư vấn',
              color: Colors.orange,
              onTap: () => context.go('/consultations'),
            ),
            _buildActionCard(
              context,
              icon: Icons.psychology,
              title: 'AI Tư vấn',
              color: Colors.purple,
              onTap: () => context.push('/ai-chat'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlantsOverview(BuildContext context, PlantState plantState) {
    final plants = plantState.plants;
    final isLoading = plantState.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cây của tôi',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (isLoading)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (plants.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.eco,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Chưa có cây nào',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/plants/add'),
                      icon: const Icon(Icons.add),
                      label: const Text('Thêm cây mới'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: plants.length > 5 ? 5 : plants.length,
              itemBuilder: (context, index) {
                final plant = plants[index];
                return Card(
                  margin: const EdgeInsets.only(right: 12),
                  child: InkWell(
                    onTap: () => context.push('/plants/${plant.id}'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 100,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.eco,
                            size: 32,
                            color: Colors.green[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            plant.plantName,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          if (plant.currentHealthScore != null)
                            Text(
                              '${plant.currentHealthScore}%',
                              style: TextStyle(
                                fontSize: 11,
                                color: _getHealthColor(plant.currentHealthScore!),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Color _getHealthColor(int health) {
    if (health >= 80) return Colors.green;
    if (health >= 50) return Colors.orange;
    return Colors.red;
  }

  void _openNotificationsSheet(BuildContext context) {
    final bloc = context.read<NotificationBloc>();
    bloc.add(LoadNotifications());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return BlocProvider<NotificationBloc>.value(
          value: bloc,
          child: const _NotificationsSheet(),
        );
      },
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              const Divider(height: 1),
              Expanded(
                child: BlocBuilder<NotificationBloc, NotificationState>(
                  builder: (context, state) {
                    if (state.status == NotificationStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state.status == NotificationStatus.error) {
                      return _buildError(context, state.errorMessage);
                    }

                    if (state.notifications.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_off_outlined,
                                size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Chưa có thông báo nào',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        context
                            .read<NotificationBloc>()
                            .add(LoadNotifications());
                      },
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: state.notifications.length,
                        itemBuilder: (context, index) {
                          final notification = state.notifications[index];
                          return _NotificationTileCompact(
                            notification: notification,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        final hasItems = state.notifications.isNotEmpty;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              const Expanded(
                child: Center(
                  child: Text(
                    'Thông báo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (hasItems)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'mark_all') {
                      context
                          .read<NotificationBloc>()
                          .add(MarkAllNotificationsAsRead());
                    } else if (value == 'delete_all') {
                      _showDeleteAllDialog(context);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'mark_all',
                      child: Row(
                        children: [
                          Icon(Icons.done_all),
                          SizedBox(width: 8),
                          Text('Đánh dấu tất cả đã đọc'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete_all',
                      child: Row(
                        children: [
                          Icon(Icons.delete_sweep, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Xóa tất cả',
                              style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                )
              else
                const SizedBox(width: 48),
            ],
          ),
        );
      },
    );
  }

  Widget _buildError(BuildContext context, String? message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(message ?? 'Có lỗi xảy ra'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<NotificationBloc>().add(LoadNotifications());
            },
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa tất cả thông báo?'),
        content: const Text(
            'Bạn có chắc muốn xóa tất cả thông báo? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<NotificationBloc>().add(DeleteAllNotifications());
              Navigator.pop(dialogContext);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

class _NotificationTileCompact extends StatelessWidget {
  final NotificationModel notification;

  const _NotificationTileCompact({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('notification_${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Xóa thông báo?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Xóa'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        context.read<NotificationBloc>().add(DeleteNotification(notification.id));
      },
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: notification.isRead
                ? Colors.grey.shade200
                : Colors.green.shade100,
            child: Icon(
              _getIcon(notification.notificationType),
              color: notification.isRead ? Colors.grey : Colors.green,
            ),
          ),
          title: Text(
            notification.title,
            style: TextStyle(
              fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notification.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _formatTime(notification.createdAt),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
          trailing: notification.isRead
              ? null
              : IconButton(
                  icon: const Icon(Icons.check_circle_outline, size: 20),
                  onPressed: () {
                    context
                        .read<NotificationBloc>()
                        .add(MarkNotificationAsRead(notification.id));
                  },
                ),
          onTap: () => _handleTap(context),
        ),
      ),
    );
  }

  void _handleTap(BuildContext tileContext) {
    if (!notification.isRead) {
      tileContext
          .read<NotificationBloc>()
          .add(MarkNotificationAsRead(notification.id));
    }
    final link = notification.link;
    if (link == null || link.isEmpty) {
      Navigator.pop(tileContext);
      return;
    }

    final rootNavigator = Navigator.of(tileContext, rootNavigator: true);
    Navigator.pop(tileContext);

    final uri = Uri.tryParse(link);
    final segments = uri?.pathSegments ?? [];

    // /consultations/{id}/chat
    if (segments.length >= 3 &&
        segments[0] == 'consultations' &&
        segments[2] == 'chat') {
      final id = int.tryParse(segments[1]);
      if (id == null) return;
      _openChat(rootNavigator, id);
      return;
    }

    // /consultations/{id}
    if (segments.length >= 2 && segments[0] == 'consultations') {
      final id = int.tryParse(segments[1]);
      if (id == null) return;
      _openConsultationDetail(rootNavigator, id);
      return;
    }

    // Fallback: dùng go_router nếu là path hợp lệ
    final appCtx = tileContext;
    appCtx.go(link);
  }

  void _openConsultationDetail(NavigatorState navigator, int id) async {
    final consultationBloc = GetIt.I<ConsultationBloc>();
    final chatBloc = GetIt.I<ChatBloc>();
    final repo = GetIt.I<ConsultationRepository>();
    try {
      final consultation = await repo.getConsultationById(id);
      navigator.push(
        MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: consultationBloc),
              BlocProvider.value(value: chatBloc),
            ],
            child: ConsultationDetailPage(consultation: consultation),
          ),
        ),
      );
    } catch (_) {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: consultationBloc..add(LoadMyConsultations()),
            child: const ConsultationListPage(),
          ),
        ),
      );
    }
  }

  void _openChat(NavigatorState navigator, int consultationId) async {
    final chatBloc = GetIt.I<ChatBloc>();
    final repo = GetIt.I<ConsultationRepository>();
    try {
      final consultation = await repo.getConsultationById(consultationId);
      navigator.push(
        MaterialPageRoute(
          builder: (_) => BlocProvider<ChatBloc>.value(
            value: chatBloc,
            child: ExpertChatPage(
              consultationId: consultation.id,
              expertUserId: consultation.expertId ?? 0,
              expertName: consultation.expertName ?? 'Chuyên gia',
              expertSpecialty: consultation.subject,
              expertAvatarUrl: null,
            ),
          ),
        ),
      );
    } catch (_) {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Không thể mở cuộc trò chuyện')),
          ),
        ),
      );
    }
  }

  IconData _getIcon(String? type) {
    switch (type) {
      case 'ExpertAdvice':
        return Icons.support_agent;
      case 'ConsultationResponse':
        return Icons.message;
      case 'Chat':
        return Icons.chat;
      default:
        return Icons.notifications;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
