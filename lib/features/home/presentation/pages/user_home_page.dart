import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

// ─── Design System ──────────────────────────────────────────────────────────

const _primaryGreen = Color(0xFF2E7D32);
const _surfaceLight = Color(0xFFF5F7FA);
const _cardWhite = Color(0xFFFFFFFF);
const _textDark = Color(0xFF1A1A2E);
const _textMuted = Color(0xFF8E99A4);

class _AppTheme {
  static const _primaryColor = _primaryGreen;
  static const _accentColor = Color(0xFF66BB6A);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryColor,
          brightness: Brightness.light,
          primary: _primaryColor,
          secondary: _accentColor,
          surface: _cardWhite,
        ),
        scaffoldBackgroundColor: _surfaceLight,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ),
        ),
        cardTheme: CardThemeData(
          color: _cardWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: _primaryColor),
        ),
      );
}

// ─── Hero Header ─────────────────────────────────────────────────────────────

class _GradientHeader extends StatelessWidget {
  const _GradientHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF43A047),
            Color(0xFF2E7D32),
            Color(0xFF1B5E20),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x402E7D32),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: 10,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Row(
                children: [
                  const Icon(
                    Icons.eco,
                    color: Colors.white,
                    size: 36,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'PlantCare',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Chăm sóc cây cảnh thông minh',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _NotificationBell(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        final hasUnread = state.unreadCount > 0;
        return GestureDetector(
          onTap: () => _openNotificationsSheet(context),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_outlined,
                    color: Colors.white, size: 22),
                if (hasUnread)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF5252),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          state.unreadCount > 9 ? '9+' : state.unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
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
}

// ─── Welcome Card ─────────────────────────────────────────────────────────────

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user = authState.user;
        final displayName = user?.fullName ?? 'Người dùng';
        final avatarUrl = user?.avatarUrl;

        ImageProvider? getAvatarImage(String? url) {
          if (url == null || url.trim().isEmpty) return null;
          if (url.trim().startsWith('data:image/') && url.contains(';base64,')) {
            try {
              final base64String = url.trim().split(';base64,').last;
              return MemoryImage(base64Decode(base64String));
            } catch (_) {
              return null;
            }
          }
          return NetworkImage(url.trim());
        }

        return Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.white.withValues(alpha: 0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2E7D32).withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: const Color(0xFF2E7D32).withValues(alpha: 0.08),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: avatarUrl != null && avatarUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image(
                              image: getAvatarImage(avatarUrl)!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(Icons.person, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào!',
                          style: TextStyle(
                            fontSize: 13,
                            color: _textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        _buildRoleBadge(user?.role),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      context.read<AuthBloc>().add(const LogoutEvent());
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFE53935),
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleBadge(UserRole? role) {
    final isAdmin = role == UserRole.admin;
    final isExpert = role == UserRole.expert;
    final label = isAdmin ? 'Quản trị viên' : (isExpert ? 'Chuyên gia' : 'Người dùng');
    final bgColor = isAdmin
        ? const Color(0xFFE3F2FD)
        : (isExpert ? const Color(0xFFF3E5F5) : const Color(0xFFE8F5E9));
    final textColor = isAdmin
        ? const Color(0xFF1565C0)
        : (isExpert ? const Color(0xFF7B1FA2) : const Color(0xFF2E7D32));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

// ─── Quick Actions ────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                'Thao tác nhanh',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
              SizedBox(width: 8),
              Text(
                '⚡',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.support_agent_rounded,
                  label: 'Tư vấn\nChuyên gia',
                  gradient: const [Color(0xFFFF7043), Color(0xFFFF5722)],
                  shadowColor: const Color(0x40FF5722),
                  onTap: () => context.go('/consultations'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.psychology_rounded,
                  label: 'AI\nTư vấn',
                  gradient: const [Color(0xFFAB47BC), Color(0xFF8E24AA)],
                  shadowColor: const Color(0x408E24AA),
                  onTap: () => context.push('/ai-chat'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.eco_rounded,
                  label: 'Thêm\nCây mới',
                  gradient: const [Color(0xFF43A047), Color(0xFF2E7D32)],
                  shadowColor: const Color(0x402E7D32),
                  onTap: () => context.push('/plants/add'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final List<Color> gradient;
  final Color shadowColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.shadowColor,
    required this.onTap,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        transform: Matrix4.diagonal3Values(_isPressed ? 0.95 : 1.0, _isPressed ? 0.95 : 1.0, 1.0),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.gradient,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.shadowColor,
                blurRadius: _isPressed ? 4 : 12,
                offset: Offset(0, _isPressed ? 2 : 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 28),
              const SizedBox(height: 8),
              Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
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

// ─── Plants Overview ──────────────────────────────────────────────────────────

class _PlantsOverview extends StatelessWidget {
  const _PlantsOverview();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlantBloc, PlantState>(
      builder: (context, plantState) {
        final plants = plantState.plants;
        final isLoading = plantState.isLoading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Cây của tôi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('🌿', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                  if (plants.isNotEmpty)
                    TextButton(
                      onPressed: () => context.go('/plants'),
                      child: const Text(
                        'Xem tất cả',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _primaryGreen,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 130,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    itemBuilder: (_, i) => Container(
                      width: 110,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
              )
            else if (plants.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 130,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFE0E0E0),
                      style: BorderStyle.solid,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.eco_outlined,
                              size: 28, color: _primaryGreen),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Chưa có cây nào',
                          style: TextStyle(
                            fontSize: 13,
                            color: _textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => context.push('/plants/add'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: _primaryGreen,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '+ Thêm cây',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 135,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: plants.length > 6 ? 6 : plants.length,
                    itemBuilder: (context, index) {
                      final plant = plants[index];
                      return _PlantCard(
                        plant: plant,
                        onTap: () => context.push('/plants/${plant.id}'),
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PlantCard extends StatefulWidget {
  final dynamic plant;
  final VoidCallback onTap;

  const _PlantCard({required this.plant, required this.onTap});

  @override
  State<_PlantCard> createState() => _PlantCardState();
}

class _PlantCardState extends State<_PlantCard> {
  bool _isPressed = false;

  Color _getHealthColor(int health) {
    if (health >= 80) return const Color(0xFF43A047);
    if (health >= 50) return const Color(0xFFFF9800);
    return const Color(0xFFE53935);
  }

  @override
  Widget build(BuildContext context) {
    final health = widget.plant.currentHealthScore ?? 0;
    final healthColor = _getHealthColor(health);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.diagonal3Values(_isPressed ? 0.96 : 1.0, _isPressed ? 0.96 : 1.0, 1.0),
        width: 115,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isPressed ? 0.06 : 0.08),
              blurRadius: _isPressed ? 6 : 14,
              offset: Offset(0, _isPressed ? 2 : 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.eco, size: 22, color: _primaryGreen),
              ),
              const Spacer(),
              Text(
                widget.plant.plantName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              if (widget.plant.currentHealthScore != null)
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEEEEE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: health / 100,
                        child: Container(
                          decoration: BoxDecoration(
                            color: healthColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$health%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: healthColor,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── User Home Page ───────────────────────────────────────────────────────────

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
    return Theme(
      data: _AppTheme.light,
      child: Scaffold(
        backgroundColor: _surfaceLight,
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 0),
              const _GradientHeader(),
              const SizedBox(height: 20),
              const _WelcomeCard(),
              const SizedBox(height: 28),
              const _QuickActions(),
              const SizedBox(height: 28),
              const _PlantsOverview(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Notifications Sheet ─────────────────────────────────────────────────────

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF8F9FB),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              _buildDragHandle(),
              _buildSheetHeader(context),
              const Divider(height: 1, indent: 20, endIndent: 20),
              Expanded(
                child: BlocBuilder<NotificationBloc, NotificationState>(
                  builder: (context, state) {
                    if (state.status == NotificationStatus.loading) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      );
                    }
                    if (state.status == NotificationStatus.error) {
                      return _buildErrorState(context, state.errorMessage);
                    }
                    if (state.notifications.isEmpty) {
                      return _buildEmptyState();
                    }
                    return RefreshIndicator(
                      color: _primaryGreen,
                      onRefresh: () async {
                        context.read<NotificationBloc>().add(LoadNotifications());
                      },
                      child: ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: state.notifications.length,
                        separatorBuilder: (_, i) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          return _NotificationTile(
                            notification: state.notifications[index],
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

  Widget _buildDragHandle() => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 4),
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      );

  Widget _buildSheetHeader(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        final hasItems = state.notifications.isNotEmpty;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.notifications_rounded,
                    size: 20, color: _primaryGreen),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Thông báo',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
              ),
              if (hasItems && state.unreadCount > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${state.unreadCount} mới',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE53935),
                    ),
                  ),
                ),
              if (hasItems)
                PopupMenuButton<String>(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.more_horiz, size: 20),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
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
                          Icon(Icons.done_all, size: 20, color: _primaryGreen),
                          SizedBox(width: 10),
                          Text('Đánh dấu tất cả đã đọc',
                              style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete_all',
                      child: Row(
                        children: [
                          Icon(Icons.delete_sweep,
                              size: 20, color: Color(0xFFE53935)),
                          SizedBox(width: 10),
                          Text('Xóa tất cả',
                              style: TextStyle(
                                  fontSize: 14, color: Color(0xFFE53935))),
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

  Widget _buildEmptyState() => Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.notifications_off_rounded,
                    size: 48, color: _textMuted),
              ),
              const SizedBox(height: 16),
              const Text(
                'Không có thông báo nào',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Bạn sẽ nhận thông báo khi có cập nhật mới',
                style: TextStyle(fontSize: 13, color: _textMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );

  Widget _buildErrorState(BuildContext context, String? message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.error_outline_rounded,
                    size: 48, color: Color(0xFFE53935)),
              ),
              const SizedBox(height: 16),
              Text(
                message ?? 'Có lỗi xảy ra',
                style: const TextStyle(fontSize: 14, color: _textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<NotificationBloc>().add(LoadNotifications());
                },
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );

  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Xóa tất cả thông báo?'),
        content: const Text(
            'Hành động này không thể hoàn tác. Bạn có chắc muốn xóa?'),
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
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFE53935)),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}

// ─── Notification Tile ─────────────────────────────────────────────────────────

class _NotificationTile extends StatefulWidget {
  final NotificationModel notification;

  const _NotificationTile({required this.notification});

  @override
  State<_NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<_NotificationTile> {
  bool _isPressed = false;

  IconData _getIcon(String? type) {
    switch (type) {
      case 'ExpertAdvice':
        return Icons.support_agent_rounded;
      case 'ConsultationResponse':
        return Icons.message_rounded;
      case 'Chat':
        return Icons.chat_rounded;
      case 'System':
        return Icons.settings_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getIconColor(String? type, bool isRead) {
    if (isRead) return _textMuted;
    switch (type) {
      case 'ExpertAdvice':
        return const Color(0xFF7B1FA2);
      case 'ConsultationResponse':
        return const Color(0xFFFF5722);
      case 'Chat':
        return const Color(0xFF2196F3);
      case 'System':
        return const Color(0xFF607D8B);
      default:
        return _primaryGreen;
    }
  }

  Color _getBgColor(String? type, bool isRead) {
    if (isRead) return const Color(0xFFF5F5F5);
    switch (type) {
      case 'ExpertAdvice':
        return const Color(0xFFF3E5F5);
      case 'ConsultationResponse':
        return const Color(0xFFFBE9E7);
      case 'Chat':
        return const Color(0xFFE3F2FD);
      case 'System':
        return const Color(0xFFECEFF1);
      default:
        return const Color(0xFFE8F5E9);
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút';
    if (diff.inHours < 24) return '${diff.inHours} giờ';
    if (diff.inDays < 7) return '${diff.inDays} ngày';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  void _handleTap() {
    if (!widget.notification.isRead) {
      context
          .read<NotificationBloc>()
          .add(MarkNotificationAsRead(widget.notification.id));
    }
    final link = widget.notification.link;
    if (link == null || link.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    Navigator.pop(context);
    final uri = Uri.tryParse(link);
    final segments = uri?.pathSegments ?? [];
    if (segments.length >= 3 &&
        segments[0] == 'consultations' &&
        segments[2] == 'chat') {
      final id = int.tryParse(segments[1]);
      if (id != null) _openChat(rootNavigator, id);
      return;
    }
    if (segments.length >= 2 && segments[0] == 'consultations') {
      final id = int.tryParse(segments[1]);
      if (id != null) _openConsultationDetail(rootNavigator, id);
      return;
    }
    context.go(link);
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

  @override
  Widget build(BuildContext context) {
    final n = widget.notification;
    final bgColor = _getBgColor(n.notificationType, n.isRead);
    final iconColor = _getIconColor(n.notificationType, n.isRead);
    final iconBg = _getIconColor(n.notificationType, n.isRead).withValues(alpha: 0.12);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        decoration: BoxDecoration(
          color: _isPressed
              ? bgColor.withValues(alpha: 0.7)
              : (n.isRead ? const Color(0xFFFAFAFA) : Colors.white),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: n.isRead
                ? const Color(0xFFEEEEEE)
                : iconColor.withValues(alpha: 0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isPressed ? 0.04 : 0.04),
              blurRadius: _isPressed ? 4 : 8,
              offset: Offset(0, _isPressed ? 1 : 2),
            ),
          ],
        ),
        child: Dismissible(
          key: Key('notification_${n.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFE53935),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                title: const Text('Xóa thông báo?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Hủy'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE53935)),
                    child: const Text('Xóa'),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) {
            context
                .read<NotificationBloc>()
                .add(DeleteNotification(n.id));
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_getIcon(n.notificationType),
                      size: 22, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    n.isRead ? FontWeight.w500 : FontWeight.w700,
                                color: _textDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (!n.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: _primaryGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n.message,
                        style: TextStyle(
                          fontSize: 13,
                          color: _textMuted,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded,
                              size: 12, color: _textMuted.withValues(alpha: 0.6)),
                          const SizedBox(width: 4),
                          Text(
                            _formatTime(n.createdAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: _textMuted.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (n.link != null && n.link!.isNotEmpty) ...[
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.arrow_forward_rounded,
                                      size: 10,
                                      color: _primaryGreen.withValues(alpha: 0.8)),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Mở ngay',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _primaryGreen.withValues(alpha: 0.8),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (!n.isRead)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        context
                            .read<NotificationBloc>()
                            .add(MarkNotificationAsRead(n.id));
                      },
                      icon: Icon(Icons.check_circle_outline,
                          size: 20, color: _textMuted),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
