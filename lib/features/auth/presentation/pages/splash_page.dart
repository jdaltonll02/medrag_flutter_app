import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  void _checkAuth() async {
    // Wait for the animation to play out
    await Future.delayed(const Duration(milliseconds: 2500));
    if (mounted) {
      context.read<AuthBloc>().add(AuthStateChecked());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go('/query');
        } else if (state is AuthUnauthenticated) {
          context.go('/onboarding');
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // CMU-red medical cross icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primaryBrand,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 60,
                ),
              )
                  .animate()
                  .fadeIn(duration: 800.ms)
                  .scale(begin: const Offset(0.6, 0.6), end: const Offset(1.0, 1.0), curve: Curves.easeOutBack),
              const SizedBox(height: 24),
              Text(
                'MedRAG',
                style: AppTextStyles.h1,
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.5, end: 0, duration: 600.ms),
              const SizedBox(height: 8),
              Text(
                'Medical Intelligence, Simplified',
                style: AppTextStyles.bodySmall.copyWith(fontSize: 14),
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.5, end: 0, duration: 600.ms),
            ],
          ),
        ),
      ),
    );
  }
}
