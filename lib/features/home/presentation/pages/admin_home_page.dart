import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/role_constants.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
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
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome card
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.red.shade100,
                          child: Icon(
                            Icons.admin_panel_settings,
                            size: 35,
                            color: Colors.red.shade700,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quản trị viên',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                'Vai trò: ${UserRole.admin.name}',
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
                ),
                const SizedBox(height: 24),

                // Stats
                Text(
                  'Tổng quan hệ thống',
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
                    _buildStatCard(
                      context,
                      icon: Icons.people,
                      title: 'Người dùng',
                      value: '100',
                      color: Colors.blue,
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.grass,
                      title: 'Cây cảnh',
                      value: '350',
                      color: Colors.green,
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.support_agent,
                      title: 'Chuyên gia',
                      value: '10',
                      color: Colors.orange,
                    ),
                    _buildStatCard(
                      context,
                      icon: Icons.help,
                      title: 'Yêu cầu',
                      value: '45',
                      color: Colors.purple,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Admin Actions
                Text(
                  'Quản lý hệ thống',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildMenuTile(
                      context,
                      icon: Icons.people,
                      title: 'Quản lý người dùng',
                      subtitle: 'Thêm, sửa, xóa người dùng',
                      onTap: () {},
                    ),
                    _buildMenuTile(
                      context,
                      icon: Icons.eco,
                      title: 'Quản lý loài cây',
                      subtitle: 'Thêm, sửa, xóa loài cây',
                      onTap: () {},
                    ),
                    _buildMenuTile(
                      context,
                      icon: Icons.support_agent,
                      title: 'Quản lý chuyên gia',
                      subtitle: 'Phân công, thăng cấp chuyên gia',
                      onTap: () {},
                    ),
                    _buildMenuTile(
                      context,
                      icon: Icons.analytics,
                      title: 'Báo cáo thống kê',
                      subtitle: 'Xem báo cáo hệ thống',
                      onTap: () {},
                    ),
                    _buildMenuTile(
                      context,
                      icon: Icons.settings,
                      title: 'Cài đặt',
                      subtitle: 'Cấu hình hệ thống',
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
