import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          _buildHeader(context),
          _buildDrawerItem(
            icon: Icons.chat_bubble_outline,
            label: 'New Query',
            onTap: () {
              Navigator.pop(context);
              context.go('/query');
            },
          ),
          _buildDrawerItem(
            icon: Icons.history,
            label: 'History',
            onTap: () {
              Navigator.pop(context);
              context.go('/history');
            },
          ),
          _buildDrawerItem(
            icon: Icons.person_outline,
            label: 'Profile',
            onTap: () {
              Navigator.pop(context);
              context.go('/profile');
            },
          ),
          const Divider(indent: 16, endIndent: 16),
          _buildDrawerItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () {
              // Navigation to settings
            },
          ),
          const Spacer(),
          _buildDrawerItem(
            icon: Icons.logout,
            label: 'Sign Out',
            onTap: () {
              context.read<AuthBloc>().add(LogoutRequested());
              context.go('/login');
            },
            isDanger: true,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 64, 16, 24),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primaryBrand,
            child: Icon(Icons.person, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            'MedRAG User',
            style: AppTextStyles.h3.copyWith(fontSize: 18),
          ),
          Text(
            'Medical Professional',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDanger ? AppColors.error : AppColors.textPrimary,
      ),
      title: Text(
        label,
        style: AppTextStyles.bodyMedium.copyWith(
          color: isDanger ? AppColors.error : AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
