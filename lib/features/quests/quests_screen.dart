import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/quick_add_bar.dart';
import '../../data/models/quest.dart';
import '../../providers/quest_provider.dart';
import '../profile/level_up_dialog.dart';
import 'quest_detail_screen.dart';
import 'widgets/quest_card.dart';
import 'widgets/quest_form_sheet.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  // 0=All, 1=Active, 2=Done, 3=Failed
  int _filterIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Consumer<QuestProvider>(
      builder: (context, provider, _) {
        final hunter = provider.hunter;
        final penalties = provider.penaltyQuests;
        final allQuests = List<Quest>.from(provider.quests)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final list = switch (_filterIndex) {
          0 => allQuests,
          1 => provider.activeQuests,
          2 => provider.completedQuests,
          _ => provider.failedQuests,
        };

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Clean header with Hunter XP + inline Quick Add box
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SystemLabel('[ QUEST BOARD ]', fontSize: 13),
                          const SizedBox(width: 8),
                          Text('LV. ${hunter.level}', style: AppTextStyles.xpLabel),
                          const Spacer(),
                          if (hunter.streakDays > 0) ...[
                            const Icon(
                              Icons.local_fire_department_rounded,
                              size: 14,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${hunter.streakDays}d',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          RankBadge(
                            rank: hunter.rankLabel,
                            color: hunter.rank.name == 's'
                                ? AppColors.gold
                                : AppColors.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      XpProgressBar(
                        progress: hunter.xpProgress,
                        currentXp: hunter.currentXp,
                        maxXp: hunter.xpToNextLevel,
                        height: 6,
                      ),
                      const SizedBox(height: 12),
                      QuickAddBar(
                        hintText: 'Quick add a quest...',
                        leadingIcon: Icons.shield_outlined,
                        expandTooltip: 'Add with deadline, rarity & penalty',
                        onSubmit: (text) => provider.addQuest(Quest(title: text)),
                        onExpand: () => _openForm(context),
                      ),
                    ],
                  ),
                ),

                // Scrollable filter pills: All, Active, Done, Failed
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All (${provider.quests.length})',
                        selected: _filterIndex == 0,
                        onTap: () => setState(() => _filterIndex = 0),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'Active (${provider.activeQuests.length})',
                        selected: _filterIndex == 1,
                        onTap: () => setState(() => _filterIndex = 1),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'Done (${provider.completedQuests.length})',
                        selected: _filterIndex == 2,
                        onTap: () => setState(() => _filterIndex = 2),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'Failed (${provider.failedQuests.length})',
                        selected: _filterIndex == 3,
                        onTap: () => setState(() => _filterIndex = 3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      if (_filterIndex == 1 && penalties.isNotEmpty) ...[
                        SectionHeader(
                          title: 'PENALTIES',
                          subtitle: '${penalties.length} urgent',
                        ),
                        ...penalties.map(
                          (q) => QuestCard(
                            key: ValueKey(q.id),
                            quest: q,
                            onTap: () => _openDetail(context, q),
                            onComplete: () => _complete(context, provider, q),
                            onEdit: () => _openForm(context, quest: q),
                            onDelete: () => _delete(context, provider, q),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SectionHeader(
                          title: 'ACTIVE QUESTS',
                          subtitle: '${list.length} remaining',
                        ),
                      ],
                      if (list.isEmpty)
                        EmptyStateView(
                          icon: _filterIndex == 1 || _filterIndex == 0
                              ? Icons.shield_outlined
                              : Icons.inventory_2_outlined,
                          title: _filterIndex == 0
                              ? 'No quests yet'
                              : _filterIndex == 1
                                  ? 'No active quests'
                                  : _filterIndex == 2
                                      ? 'No completed quests yet'
                                      : 'No failed quests',
                          subtitle: _filterIndex <= 1
                              ? 'Type above to add a quest in seconds.'
                              : 'Your history will appear here.',
                          accentColor: _filterIndex == 2
                              ? AppColors.success
                              : AppColors.primary,
                        )
                      else
                        ...list.asMap().entries.map(
                              (e) => QuestCard(
                                key: ValueKey(e.value.id),
                                quest: e.value,
                                onTap: () => _openDetail(context, e.value),
                                onComplete: (e.value.status == QuestStatus.active ||
                                        e.value.status == QuestStatus.penalty)
                                    ? () => _complete(context, provider, e.value)
                                    : null,
                                onFail: e.value.status == QuestStatus.active
                                    ? () => _fail(context, provider, e.value)
                                    : null,
                                onEdit: () => _openForm(context, quest: e.value),
                                onDelete: () => _delete(context, provider, e.value),
                              )
                                  .animate(delay: (e.key * 25).ms)
                                  .fadeIn(duration: 200.ms)
                                  .slideY(begin: 0.02),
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

  void _openForm(BuildContext context, {Quest? quest}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuestFormSheet(quest: quest),
    );
  }

  void _openDetail(BuildContext context, Quest quest) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuestDetailScreen(questId: quest.id)),
    );
  }

  Future<void> _complete(
    BuildContext context,
    QuestProvider provider,
    Quest q,
  ) async {
    final res = await provider.completeQuest(q.id);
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
          content: Text('Completed "${q.title}" (+${q.xpReward} XP)'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _fail(
    BuildContext context,
    QuestProvider provider,
    Quest q,
  ) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Mark quest failed?',
      message: q.hasPenalty
          ? 'This will trigger its penalty task and XP deduction.'
          : 'This quest will move to Failed.',
      confirmLabel: 'Mark Failed',
    );
    if (ok) {
      await provider.failQuest(q.id);
    }
  }

  Future<void> _delete(
    BuildContext context,
    QuestProvider provider,
    Quest q,
  ) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Delete quest?',
      message: '"${q.title}" will be removed permanently.',
    );
    if (ok) {
      await provider.deleteQuest(q.id);
    }
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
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
          color: selected ? AppColors.primarySoft : AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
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
