import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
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
            : AppColors.primary;

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              physics: const BouncingScrollPhysics(),
              children: [
                // Top header actions
                PageHeader(
                  eyebrow: 'HUNTER STATUS',
                  title: 'Profile',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CircleIconBtn(
                        tooltip: 'Ranks',
                        icon: Icons.emoji_events_outlined,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RankProgressionScreen(
                              currentRank: hunter.rank,
                              currentLevel: hunter.level,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _CircleIconBtn(
                        tooltip: 'Settings & CSV Backup',
                        icon: Icons.settings_outlined,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Hero card (clean, flat, minimal)
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _pickAvatar(provider),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.bgElevated,
                              backgroundImage: hunter.profileImagePath != null &&
                                      File(hunter.profileImagePath!).existsSync()
                                  ? FileImage(File(hunter.profileImagePath!))
                                  : null,
                              child: hunter.profileImagePath != null &&
                                      File(hunter.profileImagePath!).existsSync()
                                  ? null
                                  : Text(
                                      hunter.name.isNotEmpty
                                          ? hunter.name[0].toUpperCase()
                                          : 'H',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: rankColor,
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
                                    style: AppTextStyles.heading1.copyWith(fontSize: 21)),
                                if (hunter.title != null &&
                                    hunter.title!.isNotEmpty)
                                  Text(
                                    hunter.title!,
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Text(
                                  '${hunter.rankLabel}-RANK  •  Level ${hunter.level}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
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
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms),

                const SizedBox(height: 12),

                // 3 KPI tiles (with glowing center Quests tile)
                Row(
                  children: [
                    _QuickTile(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Streak',
                      value: '${hunter.streakDays}d',
                      highlighted: false,
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.shield_rounded,
                      label: 'Quests',
                      value: '${hunter.totalQuestsCompleted}',
                      highlighted: true,
                    ),
                    const SizedBox(width: 10),
                    _QuickTile(
                      icon: Icons.warning_amber_rounded,
                      label: 'Penalties',
                      value:
                          '${hunter.totalPenaltiesCompleted}/${hunter.totalPenaltiesFaced}',
                      highlighted: false,
                    ),
                  ],
                ),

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
                        color: AppColors.primaryBright,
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
                        color: AppColors.primaryBright,
                        icon: Icons.shield_outlined,
                      ),
                      StatBar(
                        label: 'Perception',
                        value: hunter.stats.perception,
                        color: AppColors.primary,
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
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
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
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.primary.withAlpha(80),
                                    ),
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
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
                                    color: AppColors.primaryBright,
                                    fontWeight: FontWeight.w700,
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

class _CircleIconBtn extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconBtn({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bgCard,
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Icon(icon, size: 18, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlighted;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 12),
        borderColor: highlighted ? AppColors.primary.withAlpha(90) : AppColors.border,
        child: Column(
          children: [
            Icon(
              icon,
              size: 16,
              color: highlighted ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(label, style: AppTextStyles.caption),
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
                  leftTitles:
                      const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:
                      const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withAlpha(80),
                          AppColors.primary.withAlpha(0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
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
