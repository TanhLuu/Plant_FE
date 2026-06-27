import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../core/constants/role_constants.dart';

const _primaryGreen = Color(0xFF2E7D32);
const _surfaceLight = Color(0xFFF5F7FA);
const _textDark = Color(0xFF1A1A2E);
const _textMuted = Color(0xFF8E99A4);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _avatarUrlController;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    final user = authState.user;
    _fullNameController = TextEditingController(text: user?.fullName ?? '');
    _avatarUrlController = TextEditingController(text: user?.avatarUrl ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthBloc>().add(const GetCurrentUserEvent());
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  ImageProvider? _getAvatarImage(String? url) {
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

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Chọn ảnh đại diện',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ImageSourceOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Thư viện',
                      color: const Color(0xFF1976D2),
                      onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ImageSourceOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Máy ảnh',
                      color: const Color(0xFF43A047),
                      onTap: () => Navigator.pop(ctx, ImageSource.camera),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 256,
        maxHeight: 256,
        imageQuality: 60,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
        final extension = file.path.split('.').last.toLowerCase();
        final format = extension == 'png' ? 'png' : 'jpeg';
        final base64String =
            'data:image/$format;base64,${base64Encode(bytes)}';
        setState(() {
          _avatarUrlController.text = base64String;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text('Lỗi chọn ảnh: $e'),
              ],
            ),
            backgroundColor: const Color(0xFFE53935),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  String _getRoleText(UserRole? role) {
    if (role == null) return 'N/A';
    switch (role) {
      case UserRole.admin:
        return 'Quản trị viên';
      case UserRole.expert:
        return 'Chuyên gia';
      case UserRole.user:
        return 'Người dùng';
    }
  }

  Color _getRoleBadgeColor(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return const Color(0xFF1565C0);
      case UserRole.expert:
        return const Color(0xFF7B1FA2);
      default:
        return _primaryGreen;
    }
  }

  Color _getRoleBgColor(UserRole? role) {
    switch (role) {
      case UserRole.admin:
        return const Color(0xFFE3F2FD);
      case UserRole.expert:
        return const Color(0xFFF3E5F5);
      default:
        return const Color(0xFFE8F5E9);
    }
  }

  void _submitProfileUpdate() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      context.read<AuthBloc>().add(UpdateProfileEvent(
            fullName: _fullNameController.text.trim(),
            avatarUrl: _avatarUrlController.text.trim().isNotEmpty
                ? _avatarUrlController.text.trim()
                : null,
          ));
    }
  }

  void _showChangePasswordSheet(BuildContext ctx) {
    final formKey = GlobalKey<FormState>();
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomCtx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev.passwordStatus != curr.passwordStatus,
          listener: (listenerCtx, state) {
            if (state.passwordStatus == PasswordStatus.success) {
              Navigator.pop(bottomCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text('Đổi mật khẩu thành công!'),
                    ],
                  ),
                  backgroundColor: _primaryGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
              context.read<AuthBloc>().add(const ResetPasswordStatusEvent());
            } else if (state.passwordStatus == PasswordStatus.failure) {
              ScaffoldMessenger.of(bottomCtx).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.white, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(state.errorMessage ??
                            'Đổi mật khẩu thất bại. Vui lòng thử lại.'),
                      ),
                    ],
                  ),
                  backgroundColor: const Color(0xFFE53935),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
              context.read<AuthBloc>().add(const ResetPasswordStatusEvent());
            }
          },
          child: StatefulBuilder(
            builder: (stateCtx, setSheetState) {
              return BlocBuilder<AuthBloc, AuthState>(
                builder: (builderCtx, state) {
                  final isLoading = state.passwordStatus == PasswordStatus.updating;
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(stateCtx).viewInsets.bottom + 24,
                      top: 24,
                      left: 24,
                      right: 24,
                    ),
                    child: SingleChildScrollView(
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE3F2FD),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.lock_reset_rounded,
                                      color: Color(0xFF1565C0), size: 22),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Đổi Mật Khẩu',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: _textDark,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => Navigator.pop(bottomCtx),
                                  icon: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.close, size: 18),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Divider(),
                            const SizedBox(height: 20),
                            _PasswordField(
                              controller: currentController,
                              label: 'Mật khẩu hiện tại',
                              icon: Icons.lock_outline_rounded,
                            ),
                            const SizedBox(height: 16),
                            _PasswordField(
                              controller: newController,
                              label: 'Mật khẩu mới',
                              icon: Icons.lock_rounded,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Vui lòng nhập mật khẩu mới';
                                }
                                if (v.length < 8) {
                                  return 'Mật khẩu phải có ít nhất 8 ký tự';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _PasswordField(
                              controller: confirmController,
                              label: 'Xác nhận mật khẩu mới',
                              icon: Icons.lock_outline_rounded,
                              validator: (v) {
                                if (v != newController.text) {
                                  return 'Mật khẩu xác nhận không khớp';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            _GradientButton(
                              label: 'Xác Nhận Đổi',
                              icon: Icons.check_rounded,
                              isLoading: isLoading,
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                                  builderCtx.read<AuthBloc>().add(
                                        ChangePasswordEvent(
                                          currentPassword:
                                              currentController.text.trim(),
                                          newPassword: newController.text.trim(),
                                        ),
                                      );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.profileStatus != current.profileStatus ||
          previous.user != current.user,
      listener: (context, state) {
        if (state.user != null) {
          final user = state.user!;
          if (state.profileStatus == ProfileStatus.success) {
            _fullNameController.text = user.fullName;
            _avatarUrlController.text = user.avatarUrl ?? '';
          } else if (state.profileStatus == ProfileStatus.initial) {
            if (_fullNameController.text.isEmpty) {
              _fullNameController.text = user.fullName;
            }
            if (_avatarUrlController.text.isEmpty) {
              _avatarUrlController.text = user.avatarUrl ?? '';
            }
          }
        }
        if (state.profileStatus == ProfileStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Text('Cập nhật thông tin thành công!'),
                ],
              ),
              backgroundColor: _primaryGreen,
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          context.read<AuthBloc>().add(const ResetProfileStatusEvent());
        } else if (state.profileStatus == ProfileStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(state.errorMessage ??
                        'Cập nhật thất bại. Vui lòng thử lại.'),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFFE53935),
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          context.read<AuthBloc>().add(const ResetProfileStatusEvent());
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state.user;
          final isUpdating = state.profileStatus == ProfileStatus.updating;
          final formattedDate = user != null
              ? DateFormat('dd/MM/yyyy').format(user.createdAt.toLocal())
              : 'N/A';
          final roleBadgeColor = _getRoleBadgeColor(user?.role);
          final roleBgColor = _getRoleBgColor(user?.role);

          return Scaffold(
            backgroundColor: _surfaceLight,
            body: user == null
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverAppBar(
                        expandedHeight: 200,
                        floating: false,
                        pinned: true,
                        backgroundColor: const Color(0xFF43A047),
                        foregroundColor: Colors.white,
                        flexibleSpace: FlexibleSpaceBar(
                          background: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF43A047),
                                  Color(0xFF2E7D32),
                                  Color(0xFF1B5E20),
                                ],
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -40,
                                  top: -20,
                                  child: Container(
                                    width: 160,
                                    height: 160,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.05),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: -20,
                                  bottom: 20,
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
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const SizedBox(height: 16),
                                      // Avatar
                                      Stack(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 4,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.2),
                                                  blurRadius: 16,
                                                  offset: const Offset(0, 6),
                                                ),
                                              ],
                                            ),
                                            child: GestureDetector(
                                              onTap: isUpdating ? null : _pickImage,
                                              child: CircleAvatar(
                                                radius: 52,
                                                backgroundColor:
                                                    const Color(0xFFE8F5E9),
                                                backgroundImage: _avatarUrlController
                                                        .text.isNotEmpty
                                                    ? _getAvatarImage(
                                                        _avatarUrlController.text)
                                                    : _getAvatarImage(
                                                        user.avatarUrl),
                                                child: (_avatarUrlController
                                                            .text.isEmpty &&
                                                        (user.avatarUrl == null ||
                                                            user.avatarUrl!
                                                                .isEmpty))
                                                    ? const Icon(Icons.person,
                                                        size: 50,
                                                        color: _primaryGreen)
                                                    : null,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: GestureDetector(
                                              onTap:
                                                  isUpdating ? null : _pickImage,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  gradient: const LinearGradient(
                                                    colors: [
                                                      Color(0xFF43A047),
                                                      Color(0xFF2E7D32),
                                                    ],
                                                  ),
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                      color: Colors.white,
                                                      width: 2),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withValues(alpha: 0.2),
                                                      blurRadius: 6,
                                                      offset: const Offset(0, 2),
                                                    ),
                                                  ],
                                                ),
                                                child: const Icon(Icons.camera_alt,
                                                    color: Colors.white, size: 18),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        title: const Text(
                          'Thông tin tài khoản',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        centerTitle: true,
                        actions: [
                          if (isUpdating)
                            const Padding(
                              padding: EdgeInsets.only(right: 16),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                          child: Column(
                            children: [
                              // Name & Role
                              Text(
                                user.fullName,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: roleBgColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _getRoleText(user.role),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: roleBadgeColor,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 28),

                              // Info Card
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE8F5E9),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: const Icon(
                                                Icons.person_rounded,
                                                size: 18,
                                                color: _primaryGreen),
                                          ),
                                          const SizedBox(width: 10),
                                          const Text(
                                            'Thông tin cá nhân',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: _textDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      const Divider(),
                                      const SizedBox(height: 16),

                                      // Email
                                      _ProfileField(
                                        icon: Icons.email_outlined,
                                        label: 'Địa chỉ Email',
                                        value: user.email,
                                        enabled: false,
                                      ),
                                      const SizedBox(height: 16),

                                      // Full Name
                                      _EditableProfileField(
                                        controller: _fullNameController,
                                        icon: Icons.person_outline_rounded,
                                        label: 'Họ và tên',
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) {
                                            return 'Vui lòng nhập họ và tên';
                                          }
                                          if (v.trim().length > 100) {
                                            return 'Họ và tên không quá 100 ký tự';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),

                                      // Member since
                                      _ProfileField(
                                        icon: Icons.calendar_today_outlined,
                                        label: 'Ngày tham gia',
                                        value: formattedDate,
                                        enabled: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Action Buttons
                              _GradientButton(
                                label: 'Lưu Thay Đổi',
                                icon: Icons.save_rounded,
                                isLoading: isUpdating,
                                onPressed:
                                    isUpdating ? null : _submitProfileUpdate,
                              ),
                              const SizedBox(height: 12),
                              _GradientButton(
                                label: 'Đổi Mật Khẩu',
                                icon: Icons.lock_open_rounded,
                                isLoading: false,
                                gradient: const [
                                  Color(0xFF1565C0),
                                  Color(0xFF0D47A1)
                                ],
                                onPressed:
                                    isUpdating ? null : () => _showChangePasswordSheet(context),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (dialogCtx) => AlertDialog(
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(20)),
                                        title: const Text('Đăng xuất'),
                                        content: const Text(
                                            'Bạn có chắc muốn đăng xuất không?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dialogCtx),
                                            child: const Text('Hủy'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(dialogCtx);
                                              context
                                                  .read<AuthBloc>()
                                                  .add(const LogoutEvent());
                                            },
                                            style: TextButton.styleFrom(
                                                foregroundColor:
                                                    const Color(0xFFE53935)),
                                            child: const Text('Đăng xuất'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFE53935),
                                    side: const BorderSide(
                                        color: Color(0xFFE53935)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16)),
                                  ),
                                  icon: const Icon(Icons.logout_rounded),
                                  label: const Text(
                                    'Đăng xuất',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ImageSourceOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool enabled;

  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: enabled ? const Color(0xFFF5F7FA) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: _textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: _textMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _textDark,
                  ),
                ),
              ],
            ),
          ),
          if (!enabled)
            const Icon(Icons.lock_outline, size: 16, color: _textMuted),
        ],
      ),
    );
  }
}

class _EditableProfileField extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final String label;
  final String? Function(String?)? validator;

  const _EditableProfileField({
    required this.controller,
    required this.icon,
    required this.label,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Container(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, size: 20, color: _primaryGreen),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
        ),
        filled: true,
        fillColor: const Color(0xFFF5F7FA),
        labelText: label,
        labelStyle: const TextStyle(color: _textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;

  const _PasswordField({
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      validator: widget.validator,
      decoration: InputDecoration(
        prefixIcon: Container(
          padding: const EdgeInsets.all(12),
          child: Icon(widget.icon, size: 20, color: const Color(0xFF1565C0)),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            size: 20,
            color: _textMuted,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xFF1565C0), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
        ),
        filled: true,
        fillColor: const Color(0xFFF5F7FA),
        labelText: widget.label,
        labelStyle: const TextStyle(color: _textMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _GradientButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;
  final List<Color> gradient;

  const _GradientButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
    this.gradient = const [Color(0xFF43A047), Color(0xFF2E7D32)],
  });

  @override
  State<_GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<_GradientButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.diagonal3Values(
          _isPressed ? 0.97 : 1.0,
          _isPressed ? 0.97 : 1.0,
          1.0,
        ),
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: widget.gradient),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: widget.gradient.first.withValues(alpha: _isPressed ? 0.3 : 0.4),
              blurRadius: _isPressed ? 6 : 12,
              offset: Offset(0, _isPressed ? 3 : 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(widget.icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          widget.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
