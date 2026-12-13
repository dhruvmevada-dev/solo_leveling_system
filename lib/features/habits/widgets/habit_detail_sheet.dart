import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/share_export_util.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/models/habit.dart';
import '../../../providers/habit_provider.dart';
import 'habit_form_sheet.dart';

class HabitDetailSheet extends StatelessWidget {
  final Habit habit;
  const HabitDetailSheet({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final completedDays = habit.completionHistory
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final accent = habit.rarityColor;

    // Last 28 days grid (4 rows x 7 columns)
    final last28 = List.generate(
      28,
      (i) => today.subtract(Duration(days: 27 - i)),
    );

    // Weekly completion counts over the last 4 weeks
    final weeklyCounts = List.generate(4, (w) {
      final weekStart = today.subtract(Duration(days: (3 - w) * 7 + 6));
      int count = 0;
      for (int d = 0; d < 7; d++) {
        if (completedDays.contains(weekStart.add(Duration(days: d)))) {
          count++;
        }
      }
      return count.toDouble();
    });

    final last30Rate =
        ((last28.where((d) => completedDays.contains(d)).length / 28) * 100).round();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            const SheetHandle(),
            Row(
              children: [
                const SystemLabel('[ HABIT ANALYTICS ]'),
                const Spacer(),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined, size: 19),
                  onPressed: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => HabitFormSheet(habit: habit),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: AppColors.danger,
                  ),
                  onPressed: () async {
                    final ok = await ConfirmDialog.show(
                      context,
                      title: 'Delete habit?',
                      message: 'Remove "${habit.title}" and its streak history?',
                    );
                    if (ok && context.mounted) {
                      await context.read<HabitProvider>().deleteHabit(habit.id);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                TagChip(label: habit.rarityLabel, color: accent),
                TagChip(label: '+${habit.xpReward} XP', color: AppColors.primary),
                TagChip(
                  label: habit.repeatConfig.frequencyLabel,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(habit.title, style: AppTextStyles.heading1.copyWith(fontSize: 21)),
            if (habit.description.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(habit.description, style: AppTextStyles.body),
            ],
            const SizedBox(height: 14),

            // KPI row
            Row(
              children: [
                _MiniStat(
                  label: 'Streak',
                  value: '${habit.currentStreak}d',
                  color: AppColors.gold,
                ),
                const SizedBox(width: 8),
                _MiniStat(
                  label: 'Best',
                  value: '${habit.longestStreak}d',
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                _MiniStat(
                  label: 'Total',
                  value: '${habit.totalCompletions}',
                  color: AppColors.success,
                ),
                const SizedBox(width: 8),
                _MiniStat(
                  label: '28d Rate',
                  value: '$last30Rate%',
                  color: accent,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 28-day heatmap calendar
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'LAST 28 DAYS'),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: last28.length,
                    itemBuilder: (_, i) {
                      final day = last28[i];
                      final isDone = completedDays.contains(day);
                      final isToday = day == today;
                      return Container(
                        decoration: BoxDecoration(
                          color: isDone
                              ? accent.withAlpha(190)
                              : AppColors.bgElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: isToday
                              ? Border.all(color: AppColors.textPrimary, width: 1.4)
                              : Border.all(
                                  color: isDone
                                      ? accent
                                      : AppColors.border,
                                ),
                        ),
                        child: Center(
                          child: Text(
                            DateFormat('d').format(day),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  isDone || isToday ? FontWeight.w700 : FontWeight.w400,
                              color: isDone
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Weekly completions bar chart
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'WEEKLY COMPLETIONS'),
                  SizedBox(
                    height: 140,
                    child: BarChart(
                      BarChartData(
                        maxY: 7,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 2,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.border,
                            strokeWidth: 0.6,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              interval: 2,
                              getTitlesWidget: (v, _) => Text(
                                '${v.toInt()}',
                                style: AppTextStyles.caption.copyWith(fontSize: 10),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (v, _) {
                                const labels = ['3w ago', '2w ago', 'Last wk', 'This wk'];
                                final idx = v.toInt();
                                if (idx < 0 || idx >= labels.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    labels[idx],
                                    style: AppTextStyles.caption.copyWith(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: List.generate(4, (i) {
                          return BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: weeklyCounts[i],
                                width: 22,
                                color: accent,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: 7,
                                  color: AppColors.bgElevated,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (habit.tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: habit.tags
                    .map((t) => TagChip(label: t, color: AppColors.textMuted))
                    .toList(),
              ),
            ],

            if (habit.hasPenalty) ...[
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(12),
                backgroundColor: AppColors.dangerSoft,
                borderColor: AppColors.danger.withAlpha(80),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        size: 16, color: AppColors.danger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        habit.penaltyDescription?.isNotEmpty == true
                            ? 'Penalty: ${habit.penaltyDescription} • Missed ${habit.totalMissedDays}x'
                            : 'Penalty enabled (-${habit.penaltyXpDeduction ?? 0} XP) • Missed ${habit.totalMissedDays}x',
                        style: AppTextStyles.caption.copyWith(color: AppColors.danger),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ShareExportUtil.copyAsJson(
                      context,
                      type: 'habit',
                      jsonMap: habit.toJson(),
                    ),
                    icon: const Icon(Icons.data_object_rounded, size: 17),
                    label: const Text('Copy JSON'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ShareExportUtil.shareAsTxtFile(
                      context,
                      fileNamePrefix: 'habit_${habit.title}',
                      title: habit.title,
                      content: habit.toTxt(),
                    ),
                    icon: const Icon(Icons.description_outlined, size: 17),
                    label: const Text('Share .txt'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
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
            Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
