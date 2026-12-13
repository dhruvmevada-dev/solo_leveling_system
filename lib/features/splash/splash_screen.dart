import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: IfritAuraBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.primary,
                  size: 36,
                ),
              )
                  .animate()
                  .fadeIn(duration: 450.ms)
                  .scale(
                    begin: const Offset(0.85, 0.85),
                    curve: Curves.easeOutBack,
                  ),
              const SizedBox(height: 22),
              const Text(
                'SOLO SYSTEM',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 4,
                  color: AppColors.textPrimary,
                ),
              ).animate(delay: 150.ms).fadeIn(duration: 400.ms),
              const SizedBox(height: 8),
              const Text(
                'IFRIT SPIRIT EDITION',
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 2.6,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBright,
                ),
              ).animate(delay: 280.ms).fadeIn(duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
