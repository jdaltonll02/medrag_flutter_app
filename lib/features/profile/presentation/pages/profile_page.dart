import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(ProfileFetched());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProfileLoaded || state is ProfileUpdated) {
            final profile = (state is ProfileLoaded) 
                ? state.profile 
                : (state as ProfileUpdated).profile;
            
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => context.go('/query'),
                  ),
                  centerTitle: true,
                  title: const Text('Profile', style: TextStyle(color: Colors.black)),
                ),
                SliverToBoxAdapter(
                  child: _buildHeader(profile),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatsRow(profile),
                        const SizedBox(height: 32),
                        _buildMenuSection('Account', [
                          _MenuAction(Icons.person_outline, 'Edit Profile', () => context.push('/profile/edit')),
                          _MenuAction(Icons.lock_outline, 'Change Password', () {}),
                          _MenuAction(Icons.notifications_none, 'Notifications', () {}),
                        ]),
                        const SizedBox(height: 24),
                        _buildMenuSection('Support', [
                          _MenuAction(Icons.help_outline, 'Help Center', () {}),
                          _MenuAction(Icons.privacy_tip_outlined, 'Privacy Policy', () {}),
                          _MenuAction(Icons.description_outlined, 'Terms of Service', () {}),
                        ]),
                        const SizedBox(height: 24),
                        _buildMenuSection('Danger Zone', [
                          _MenuAction(Icons.delete_outline, 'Delete Account', () {}, isDanger: true),
                        ]),
                        const SizedBox(height: 40),
                        OutlinedButton(
                          onPressed: () {
                            context.read<AuthBloc>().add(LogoutRequested());
                            context.go('/login');
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.error),
                            foregroundColor: AppColors.error,
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Sign Out'),
                        ).animate().fadeIn(delay: 600.ms),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          if (state is ProfileError) {
            return Scaffold(
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => context.go('/query'),
                ),
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(state.message, textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.read<ProfileBloc>().add(ProfileFetched()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildHeader(profile) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primaryBrand,
            backgroundImage: profile.avatarUrl != null ? NetworkImage(profile.avatarUrl!) : null,
            child: profile.avatarUrl == null 
                ? Text(
                    profile.name.isNotEmpty
                        ? profile.name.substring(0, 1).toUpperCase()
                        : profile.email.isNotEmpty
                            ? profile.email.substring(0, 1).toUpperCase()
                            : '?',
                    style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                  ) 
                : null,
          ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 16),
          Text(profile.name, style: AppTextStyles.h2).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryBrand,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  profile.specialty,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                profile.institution,
                style: AppTextStyles.bodySmall,
              ),
            ],
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }

  Widget _buildStatsRow(profile) {
    return Row(
      children: [
        _buildStatCard('Total Queries', profile.totalQueries.toString()),
        const SizedBox(width: 12),
        _buildStatCard('This Week', profile.weeklyQueries.toString()),
        const SizedBox(width: 12),
        _buildStatCard('Joined', 'Jan 2024'),
      ],
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildStatCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(value, style: AppTextStyles.h3.copyWith(color: AppColors.primaryBrand)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(String title, List<_MenuAction> actions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.label.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: actions.map((action) {
              final isLast = actions.indexOf(action) == actions.length - 1;
              return Column(
                children: [
                  ListTile(
                    onTap: action.onTap,
                    leading: Icon(action.icon, size: 22, color: action.isDanger ? AppColors.error : AppColors.textPrimary),
                    title: Text(
                      action.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: action.isDanger ? AppColors.error : AppColors.textPrimary,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textHint),
                  ),
                  if (!isLast) const Divider(height: 1, indent: 56, color: AppColors.border),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  _MenuAction(this.icon, this.label, this.onTap, {this.isDanger = false});
}
