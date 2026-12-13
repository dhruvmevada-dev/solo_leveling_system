import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppColors.primary.withAlpha(110),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: AppColors.primary,
                size: 40,
              ),
            ).animate().fadeIn(duration: 450.ms).scale(
                begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
            const SizedBox(height: 20),
            const Text(
              'SOLO SYSTEM',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 4,
                color: AppColors.textPrimary,
              ),
            ).animate(delay: 150.ms).fadeIn(duration: 400.ms),
            const SizedBox(height: 8),
            const Text(
              'INITIALIZING CSV STORAGE',
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 2.2,
                color: AppColors.textMuted,
              ),
            ).animate(delay: 280.ms).fadeIn(duration: 400.ms),
          ],
        ),
      ),
    );
  }
}
