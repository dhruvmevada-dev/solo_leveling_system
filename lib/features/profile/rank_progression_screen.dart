import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/hunter.dart';

class RankProgressionScreen extends StatelessWidget {
  final HunterRank currentRank;
  final int currentLevel;

  const RankProgressionScreen({
    super.key,
    required this.currentRank,
    required this.currentLevel,
  });

  @override
  Widget build(BuildContext context) {
    final ranks = [
      (
        HunterRank.e,
        'E-Rank',
        'Lv. 1 – 9',
        'Awakened beginner',
        AppColors.textMuted
      ),
      (
        HunterRank.d,
        'D-Rank',
        'Lv. 10 – 24',
        'Building discipline',
        AppColors.danger
      ),
      (
        HunterRank.c,
        'C-Rank',
        'Lv. 25 – 39',
        'Consistent executor',
        AppColors.success
      ),
      (
        HunterRank.b,
        'B-Rank',
        'Lv. 40 – 59',
        'Reliable strategist',
        AppColors.primary
      ),
      (
        HunterRank.a,
        'A-Rank',
        'Lv. 60 – 79',
        'Elite performer',
        AppColors.primary
      ),
      (HunterRank.s, 'S-Rank', 'Lv. 80+', 'Shadow Monarch', AppColors.gold),
    ];

    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: IfritAuraBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: const SystemLabel('[ RANK PROGRESSION ]', fontSize: 13)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('Hunter Ranks', style: AppTextStyles.heading1),
          const SizedBox(height: 4),
          Text('Current Level: $currentLevel', style: AppTextStyles.body),
          const SizedBox(height: 16),
          ...ranks.map((r) {
            final isCurrent = r.$1 == currentRank;
            final unlocked = currentRank.index >= r.$1.index;
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 10),
              borderColor: isCurrent ? r.$5 : AppColors.border,
              backgroundColor:
                  isCurrent ? r.$5.withAlpha(18) : AppColors.bgCard,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color:
                          unlocked ? r.$5.withAlpha(24) : AppColors.bgElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: unlocked ? r.$5.withAlpha(90) : AppColors.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        r.$1.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: unlocked ? r.$5 : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(r.$2, style: AppTextStyles.cardTitle),
                            const SizedBox(width: 8),
                            Text(r.$3, style: AppTextStyles.caption),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(r.$4, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  if (isCurrent)
                    TagChip(label: 'CURRENT', color: r.$5)
                  else if (unlocked)
                    const Icon(Icons.check_circle_rounded,
                        size: 18, color: AppColors.success)
                  else
                    const Icon(Icons.lock_outline_rounded,
                        size: 18, color: AppColors.textMuted),
                ],
              ),
            );
          }),
        ],
      ),
        ),
      ),
    );
  }
}
