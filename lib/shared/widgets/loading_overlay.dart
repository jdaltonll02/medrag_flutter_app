import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class LoadingOverlay extends StatelessWidget {
  final String message;

  const LoadingOverlay({
    super.key,
    this.message = 'Analyzing...',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: AppColors.primaryBrand,
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ).animate(onPlay: (controller) => controller.repeat())
             .fadeIn(duration: 800.ms)
             .then()
             .fadeOut(duration: 800.ms),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 200.ms);
  }
}
