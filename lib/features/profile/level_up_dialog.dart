import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';

class LevelUpDialog extends StatelessWidget {
  final int newLevel;
  const LevelUpDialog({super.key, required this.newLevel});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: AppColors.primary.withAlpha(160), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(55),
              blurRadius: 36,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primarySoft,
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              child: const Icon(
                Icons.keyboard_double_arrow_up_rounded,
                color: AppColors.primary,
                size: 38,
              ),
            ).animate().scale(duration: 450.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 18),
            const SystemLabel('[ LEVEL UP ]'),
            const SizedBox(height: 8),
            Text(
              'Level $newLevel',
              style: AppTextStyles.heading1.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your stats have increased. Keep pushing your limits.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 280.ms)
          .scale(begin: const Offset(0.92, 0.92)),
    );
  }
}
