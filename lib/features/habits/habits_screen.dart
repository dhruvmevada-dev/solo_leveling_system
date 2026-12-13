import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
        final pct = total > 0 ? done / total : 0.0;
        final items = _showAll ? provider.allHabits : provider.activeHabits;

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SystemLabel('[ HABITS ]', fontSize: 13),
                          const Spacer(),
                          Text(
                            '$done / $total today',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 6,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.bgElevated,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: AnimatedFractionallySizedBox(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.centerLeft,
                            widthFactor: pct.clamp(0.0, 1.0),
                            child: Container(color: AppColors.success),
                          ),
                        ),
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
                          accentColor: AppColors.success,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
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
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      borderColor: done ? AppColors.success.withAlpha(80) : AppColors.border,
      backgroundColor: done ? AppColors.successSoft : AppColors.bgCard,
      onTap: onTap,
      child: Row(
        children: [
          GestureDetector(
            onTap: done ? null : onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.success : Colors.transparent,
                border: Border.all(
                  color: done ? AppColors.success : rColor,
                  width: 2,
                ),
              ),
              child: done
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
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
                const SizedBox(height: 4),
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
                    Text(
                      habit.repeatConfig.frequencyLabel,
                      style: AppTextStyles.caption,
                    ),
                    Text(
                      '+${habit.xpReward} XP',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (habit.hasPenalty)
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 13,
                        color: AppColors.danger,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (habit.currentStreak > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${habit.currentStreak}d',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                ),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.successSoft : AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.success : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.success : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
