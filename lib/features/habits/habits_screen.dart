import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_share_menu.dart';
import '../../core/widgets/quick_add_bar.dart';
import '../../data/models/habit.dart';
import '../../providers/habit_provider.dart';
import '../profile/level_up_dialog.dart';
import 'widgets/habit_detail_sheet.dart';
import 'widgets/habit_form_sheet.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final done = provider.completedToday.length;
        final total = provider.activeHabits.length;
        final items = _showAll ? provider.allHabits : provider.activeHabits;

        final now = DateTime.now();
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PageHeader(
                        eyebrow: 'ROUTINES & STREAKS',
                        title: 'Daily Habits',
                        trailing: Text(
                          '$done / $total today',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 7-Day Ifrit Date Strip
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: weekDays.map((d) {
                          final isToday = d.year == now.year &&
                              d.month == now.month &&
                              d.day == now.day;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 42,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              color: isToday
                                  ? AppColors.primarySoft
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isToday
                                  ? Border.all(
                                      color: AppColors.primary.withAlpha(120),
                                      width: 0.8,
                                    )
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${d.day}',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: isToday
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('EEE').format(d),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: isToday
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),

                      QuickAddBar(
                        hintText: 'Quick add a habit...',
                        leadingIcon: Icons.repeat_rounded,
                        expandTooltip: 'Add with frequency, rarity & penalty',
                        onSubmit: (text) => provider.addHabit(Habit(title: text)),
                        onExpand: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const HabitFormSheet(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _TabPill(
                            label: 'Today (${provider.activeHabits.length})',
                            selected: !_showAll,
                            onTap: () => setState(() => _showAll = false),
                          ),
                          const SizedBox(width: 8),
                          _TabPill(
                            label: 'All (${provider.allHabits.length})',
                            selected: _showAll,
                            onTap: () => setState(() => _showAll = true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? const EmptyStateView(
                          icon: Icons.repeat_rounded,
                          title: 'No habits yet',
                          subtitle: 'Type above to start building daily streaks.',
                          accentColor: AppColors.primary,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                          physics: const BouncingScrollPhysics(),
                          itemCount: items.length,
                          itemBuilder: (context, i) {
                            final h = items[i];
                            return _HabitRow(
                              key: ValueKey(h.id),
                              habit: h,
                              onTap: () => showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => HabitDetailSheet(habit: h),
                              ),
                              onToggle: () => _complete(context, provider, h),
                              onEdit: () => showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => HabitFormSheet(habit: h),
                              ),
                              onDelete: () async {
                                final ok = await ConfirmDialog.show(
                                  context,
                                  title: 'Delete habit?',
                                  message:
                                      'Remove "${h.title}" and its streak history?',
                                );
                                if (ok) await provider.deleteHabit(h.id);
                              },
                            )
                                .animate(delay: (i * 25).ms)
                                .fadeIn(duration: 200.ms)
                                .slideY(begin: 0.02);
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _complete(
    BuildContext context,
    HabitProvider provider,
    Habit h,
  ) async {
    if (h.isCompletedToday) return;
    final res = await provider.completeHabit(h.id);
    if (!context.mounted) return;
    if (res.didLevelUp) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => LevelUpDialog(newLevel: res.newLevel),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Done "${h.title}" (+${h.xpReward} XP)'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

class _HabitRow extends StatelessWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _HabitRow({
    super.key,
    required this.habit,
    required this.onTap,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final done = habit.isCompletedToday;
    final rColor = habit.rarityColor;
    final ringColor = done ? AppColors.success : AppColors.primary;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      onTap: onTap,
      child: Row(
        children: [
          GestureDetector(
            onTap: done ? null : onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.successSoft : Colors.transparent,
                border: Border.all(
                  color: ringColor,
                  width: 1.8,
                ),
              ),
              child: done
                  ? const Icon(Icons.check_rounded, size: 16, color: AppColors.success)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: done ? AppColors.textSecondary : AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (done)
                      const StatusBadge(
                        label: 'Completed',
                        color: AppColors.success,
                        icon: Icons.check_circle_outline_rounded,
                      )
                    else
                      TagChip(label: habit.rarityLabel, color: rColor),
                    TagChip(
                      label: '+${habit.xpReward} XP',
                      color: AppColors.primary,
                    ),
                    if (habit.hasPenalty)
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 13,
                        color: AppColors.danger,
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      habit.repeatConfig.frequencyLabel,
                      style: AppTextStyles.caption,
                    ),
                    if (habit.currentStreak > 0) ...[
                      Text('  •  ', style: AppTextStyles.caption),
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 13,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${habit.currentStreak}d streak',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryBright,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          ItemShareMenu(
            itemType: 'habit',
            title: habit.title,
            jsonMap: habit.toJson(),
            txtContent: habit.toTxt(),
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary.withAlpha(110) : AppColors.border,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
