import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../core/constants/role_constants.dart';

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

    // Fetch the latest profile data from server on entry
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
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Thư viện ảnh'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Máy ảnh'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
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
        final base64String = 'data:image/$format;base64,${base64Encode(bytes)}';
        
        setState(() {
          _avatarUrlController.text = base64String;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi chọn ảnh: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Helper method to translate UserRole to readable Vietnamese text
  String _getRoleText(UserRole? role) {
    if (role == null) return 'N/A';
    switch (role) {
      case UserRole.admin:
        return 'Quản trị viên';
      case UserRole.expert:
        return 'Chuyên gia';
      case UserRole.user:
      default:
        return 'Người dùng';
    }
  }

  void _submitProfileUpdate() {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      context.read<AuthBloc>().add(
            UpdateProfileEvent(
              fullName: _fullNameController.text.trim(),
              avatarUrl: _avatarUrlController.text.trim().isNotEmpty
                  ? _avatarUrlController.text.trim()
                  : null,
            ),
          );
    }
  }

  void _showChangePasswordBottomSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool currentPasswordVisible = false;
    bool newPasswordVisible = false;
    bool confirmPasswordVisible = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (bottomSheetCtx) {
        return BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) => prev.passwordStatus != curr.passwordStatus,
          listener: (listenerCtx, state) {
            if (state.passwordStatus == PasswordStatus.success) {
              Navigator.pop(bottomSheetCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: const [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Đổi mật khẩu thành công!'),
                    ],
                  ),
                  backgroundColor: Colors.green.shade600,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
              context.read<AuthBloc>().add(const ResetPasswordStatusEvent());
            } else if (state.passwordStatus == PasswordStatus.failure) {
              ScaffoldMessenger.of(bottomSheetCtx).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.errorMessage ?? 'Đổi mật khẩu thất bại. Vui lòng thử lại.',
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: Colors.red.shade600,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
              context.read<AuthBloc>().add(const ResetPasswordStatusEvent());
            }
          },
          child: StatefulBuilder(
            builder: (stateCtx, setState) {
              return BlocBuilder<AuthBloc, AuthState>(
                builder: (builderCtx, state) {
                  final isUpdatingPassword = state.passwordStatus == PasswordStatus.updating;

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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Đổi Mật Khẩu',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade800,
                                      ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: isUpdatingPassword ? null : () => Navigator.pop(bottomSheetCtx),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            const SizedBox(height: 16),

                            // Current Password
                            TextFormField(
                              controller: currentPasswordController,
                              obscureText: !currentPasswordVisible,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng nhập mật khẩu hiện tại';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: 'Mật khẩu hiện tại',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    currentPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(() => currentPasswordVisible = !currentPasswordVisible),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // New Password
                            TextFormField(
                              controller: newPasswordController,
                              obscureText: !newPasswordVisible,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng nhập mật khẩu mới';
                                }
                                if (value.length < 8) {
                                  return 'Mật khẩu mới phải có ít nhất 8 ký tự';
                                }
                                if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*(),.?":{}|<>]).*$').hasMatch(value)) {
                                  return 'Mật khẩu phải chứa ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: 'Mật khẩu mới',
                                prefixIcon: const Icon(Icons.lock_reset_outlined),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    newPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(() => newPasswordVisible = !newPasswordVisible),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Confirm Password
                            TextFormField(
                              controller: confirmPasswordController,
                              obscureText: !confirmPasswordVisible,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Vui lòng xác nhận mật khẩu mới';
                                }
                                if (value != newPasswordController.text) {
                                  return 'Mật khẩu xác nhận không khớp';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: 'Xác nhận mật khẩu mới',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    confirmPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () => setState(() => confirmPasswordVisible = !confirmPasswordVisible),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Confirm Button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: isUpdatingPassword
                                    ? null
                                    : () {
                                        if (formKey.currentState!.validate()) {
                                          context.read<AuthBloc>().add(
                                                ChangePasswordEvent(
                                                  currentPassword: currentPasswordController.text.trim(),
                                                  newPassword: newPasswordController.text.trim(),
                                                ),
                                              );
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: isUpdatingPassword
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
                                        'Xác Nhận Đổi',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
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
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.profileStatus != current.profileStatus ||
          previous.user != current.user,
      listener: (context, state) {
        // Sync inputs from user data only on initial load or after a successful update
        if (state.user != null) {
          final user = state.user!;
          if (state.profileStatus == ProfileStatus.success) {
            _fullNameController.text = user.fullName;
            _avatarUrlController.text = user.avatarUrl ?? '';
          } else if (state.profileStatus == ProfileStatus.initial) {
            // Only sync on initial load if the controller is empty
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
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Cập nhật thông tin cá nhân thành công!'),
                ],
              ),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          context.read<AuthBloc>().add(const ResetProfileStatusEvent());
        } else if (state.profileStatus == ProfileStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.errorMessage ?? 'Cập nhật thất bại. Vui lòng thử lại.',
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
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

          return Scaffold(
            appBar: AppBar(
              title: const Text('Thông tin tài khoản'),
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
            body: user == null
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        // Gradient Header with Overlapping Avatar
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.green.shade700,
                                    Colors.teal.shade500,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(24),
                                  bottomRight: Radius.circular(24),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 50,
                              child: Stack(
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
                                          color: Colors.black.withValues(alpha: 0.1),
                                          blurRadius: 10,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: isUpdating ? null : _pickImage,
                                        customBorder: const CircleBorder(),
                                        child: CircleAvatar(
                                          radius: 60,
                                          backgroundColor: Colors.green.shade50,
                                          backgroundImage: _avatarUrlController.text.trim().isNotEmpty
                                              ? _getAvatarImage(_avatarUrlController.text.trim())
                                              : _getAvatarImage(user.avatarUrl),
                                          child: (_avatarUrlController.text.trim().isEmpty &&
                                                  (user.avatarUrl == null || user.avatarUrl!.isEmpty))
                                              ? Icon(
                                                  Icons.person,
                                                  size: 70,
                                                  color: Colors.green.shade700,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Material(
                                      elevation: 3,
                                      shape: const CircleBorder(),
                                      color: Colors.green.shade700,
                                      child: InkWell(
                                        onTap: isUpdating ? null : _pickImage,
                                        customBorder: const CircleBorder(),
                                        child: const Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Icon(
                                            Icons.camera_alt,
                                            size: 20,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 70),

                        // User Name & Role Display
                        Text(
                          user.fullName,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.green.shade200,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            _getRoleText(user.role),
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Profile Form Card
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Thông tin chi tiết',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green.shade800,
                                          ),
                                    ),
                                    const Divider(height: 24),

                                    // Email (Read-Only)
                                    TextFormField(
                                      initialValue: user.email,
                                      readOnly: true,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Địa chỉ Email',
                                        prefixIcon: const Icon(Icons.email_outlined),
                                        suffixIcon: const Icon(Icons.lock_outline, size: 20),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade100,
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Full Name (Editable)
                                    TextFormField(
                                      controller: _fullNameController,
                                      validator: (value) {
                                        if (value == null || value.trim().isEmpty) {
                                          return 'Vui lòng nhập họ và tên';
                                        }
                                        if (value.trim().length > 100) {
                                          return 'Họ và tên không quá 100 ký tự';
                                        }
                                        return null;
                                      },
                                      decoration: InputDecoration(
                                        labelText: 'Họ và tên',
                                        prefixIcon: const Icon(Icons.person_outline),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),



                                    // Member Since (Read-Only)
                                    TextFormField(
                                      initialValue: formattedDate,
                                      readOnly: true,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        labelText: 'Ngày tham gia',
                                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey.shade100,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Action Buttons: Save and Logout
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              // Save Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: isUpdating ? null : _submitProfileUpdate,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade700,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 2,
                                  ),
                                  child: isUpdating
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                      : const Text(
                                          'Lưu Thay Đổi',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Change Password Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  onPressed: isUpdating ? null : () => _showChangePasswordBottomSheet(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal.shade600,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 2,
                                  ),
                                  icon: const Icon(Icons.lock_open),
                                  label: const Text(
                                    'Đổi Mật Khẩu',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Logout Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (dialogCtx) => AlertDialog(
                                        title: const Text('Đăng xuất'),
                                        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(dialogCtx),
                                            child: const Text('Hủy'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(dialogCtx);
                                              context.read<AuthBloc>().add(const LogoutEvent());
                                            },
                                            child: Text(
                                              'Đăng xuất',
                                              style: TextStyle(color: Colors.red.shade700),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red.shade700,
                                    side: BorderSide(color: Colors.red.shade300),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.logout),
                                  label: const Text(
                                    'Đăng xuất',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}
