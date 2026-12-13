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
        final penalties = provider.penaltyQuests;
        final active = provider.activeQuests;
        final done = provider.completedQuests;
        final allQuests = List<Quest>.from(provider.quests)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final pendingXp = active.fold<int>(0, (sum, q) => sum + q.xpReward);

        final list = switch (_filterIndex) {
          0 => allQuests,
          1 => active,
          2 => done,
          _ => provider.failedQuests,
        };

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
                      const PageHeader(
                        eyebrow: 'QUEST BOARD',
                        title: 'Quests',
                      ),
                      const SizedBox(height: 12),
                      // Useful Quest Board Summary Strip (replaces redundant XP/rank box)
                      GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            _QuestMetric(
                              label: 'Active',
                              value: '${active.length}',
                              color: AppColors.primary,
                            ),
                            _Divider(),
                            _QuestMetric(
                              label: penalties.isNotEmpty ? 'Penalties' : 'Done',
                              value: penalties.isNotEmpty
                                  ? '${penalties.length}'
                                  : '${done.length}',
                              color: penalties.isNotEmpty
                                  ? AppColors.danger
                                  : AppColors.success,
                            ),
                            _Divider(),
                            _QuestMetric(
                              label: 'Up for grabs',
                              value: '+$pendingXp XP',
                              color: AppColors.textPrimary,
                            ),
                          ],
                        ),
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

                // Filter tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'Active (${active.length})',
                        selected: _filterIndex == 1,
                        onTap: () => setState(() => _filterIndex = 1),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'All (${provider.quests.length})',
                        selected: _filterIndex == 0,
                        onTap: () => setState(() => _filterIndex = 0),
                      ),
                      const SizedBox(width: 8),
                      _FilterPill(
                        label: 'Done (${done.length})',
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
                const SizedBox(height: 10),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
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
                          icon: _filterIndex <= 1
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

class _QuestMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _QuestMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 1),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      color: AppColors.border,
    );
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
