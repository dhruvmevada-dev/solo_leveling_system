import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/hunter.dart';
import '../../providers/quest_provider.dart';
import 'rank_progression_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuestProvider>(
      builder: (context, provider, _) {
        final hunter = provider.hunter;
        final rankColor = hunter.rank == HunterRank.s
            ? AppColors.gold
            : hunter.rank == HunterRank.c
                ? AppColors.success
                : AppColors.primary;

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
              physics: const BouncingScrollPhysics(),
              children: [
                // Top header actions
                Row(
                  children: [
                    const SystemLabel('[ PROFILE ]', fontSize: 13),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Ranks',
                      icon: const Icon(Icons.military_tech_outlined,
                          color: AppColors.textSecondary),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RankProgressionScreen(
                            currentRank: hunter.rank,
                            currentLevel: hunter.level,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Settings & CSV Backup',
                      icon: const Icon(Icons.settings_outlined,
                          color: AppColors.textSecondary),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Hero card
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _pickAvatar(provider),
                            child: Container(
                              width: 66,
                              height: 66,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.bgElevated,
                                border: Border.all(color: rankColor, width: 2),
                              ),
                              child: hunter.profileImagePath != null &&
                                      File(hunter.profileImagePath!)
                                          .existsSync()
                                  ? ClipOval(
                                      child: Image.file(
                                        File(hunter.profileImagePath!),
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        hunter.name.isNotEmpty
                                            ? hunter.name[0].toUpperCase()
                                            : 'H',
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          color: rankColor,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(hunter.name,
                                    style: AppTextStyles.heading1),
                                if (hunter.title != null &&
                                    hunter.title!.isNotEmpty)
                                  Text(
                                    hunter.title!,
                                    style: AppTextStyles.caption.copyWith(
                                      color: rankColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    RankBadge(
                                      rank: hunter.rankLabel,
                                      color: rankColor,
                                      fontSize: 10.5,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Level ${hunter.level}',
                                      style: AppTextStyles.xpLabel,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      XpProgressBar(
                        progress: hunter.xpProgress,
                        currentXp: hunter.currentXp,
                        maxXp: hunter.xpToNextLevel,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _QuickTile(
                            label: 'Streak',
                            value: '${hunter.streakDays}d',
                            color: AppColors.gold,
                          ),
                          const SizedBox(width: 8),
                          _QuickTile(
                            label: 'Quests',
                            value: '${hunter.totalQuestsCompleted}',
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          _QuickTile(
                            label: 'Penalties',
                            value:
                                '${hunter.totalPenaltiesCompleted}/${hunter.totalPenaltiesFaced}',
                            color: AppColors.danger,
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms),

                const SizedBox(height: 14),

                // Stats
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(title: 'ATTRIBUTES'),
                      StatBar(
                        label: 'Strength',
                        value: hunter.stats.strength,
                        color: AppColors.primary,
                        icon: Icons.fitness_center_rounded,
                      ),
                      StatBar(
                        label: 'Agility',
                        value: hunter.stats.agility,
                        color: AppColors.success,
                        icon: Icons.directions_run_rounded,
                      ),
                      StatBar(
                        label: 'Intelligence',
                        value: hunter.stats.intelligence,
                        color: AppColors.primary,
                        icon: Icons.psychology_outlined,
                      ),
                      StatBar(
                        label: 'Endurance',
                        value: hunter.stats.endurance,
                        color: AppColors.danger,
                        icon: Icons.shield_outlined,
                      ),
                      StatBar(
                        label: 'Perception',
                        value: hunter.stats.perception,
                        color: AppColors.gold,
                        icon: Icons.visibility_outlined,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 7-day XP chart
                _XpChartCard(hunter: hunter),

                const SizedBox(height: 14),

                // Achievements
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: 'ACHIEVEMENTS',
                        subtitle: '${hunter.achievements.length} unlocked',
                      ),
                      if (hunter.achievements.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Complete quests, habits, or penalties to unlock achievements.',
                            style: AppTextStyles.body,
                          ),
                        )
                      else
                        ...hunter.achievements.map(
                          (a) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.goldSoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      a.icon,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(a.title,
                                          style: AppTextStyles.cardTitle
                                              .copyWith(fontSize: 13.5)),
                                      Text(a.description,
                                          style: AppTextStyles.caption),
                                    ],
                                  ),
                                ),
                                Text(
                                  '+${a.xpBonus} XP',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAvatar(QuestProvider provider) async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      await provider.updateProfileImage(picked.path);
    }
  }
}

class _QuickTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _QuickTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(55)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10.5)),
          ],
        ),
      ),
    );
  }
}

class _XpChartCard extends StatelessWidget {
  final Hunter hunter;
  const _XpChartCard({required this.hunter});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final spots = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final key = DateTime(day.year, day.month, day.day);
      final xp = hunter.xpHistory[key] ?? 0;
      return FlSpot(i.toDouble(), xp.toDouble());
    });
    final labels = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      return days[day.weekday - 1];
    });

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'XP — LAST 7 DAYS'),
          SizedBox(
            height: 130,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: AppColors.border, strokeWidth: 0.6),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 20,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= labels.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          labels[idx],
                          style: AppTextStyles.caption.copyWith(fontSize: 10.5),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 2.2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primarySoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
