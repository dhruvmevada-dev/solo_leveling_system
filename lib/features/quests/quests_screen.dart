import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/quick_add_bar.dart';
import '../../data/models/quest.dart';
import '../../providers/habit_provider.dart';
import '../../providers/quest_provider.dart';
import '../../providers/todo_provider.dart';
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
    final habitProvider = context.watch<HabitProvider>();
    final todoProvider = context.watch<TodoProvider>();

    return Consumer<QuestProvider>(
      builder: (context, provider, _) {
        final penalties = provider.penaltyQuests;
        final active = provider.activeQuests;
        final done = provider.completedQuests;
        final allQuests = List<Quest>.from(provider.quests)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final questXpLeft = active.fold<int>(0, (s, q) => s + q.xpReward) +
            penalties.fold<int>(0, (s, q) => s + q.xpReward);
        final habitXpLeft =
            habitProvider.pendingToday.fold<int>(0, (s, h) => s + h.xpReward);
        final todoXpLeft =
            todoProvider.pendingTodos.fold<int>(0, (s, t) => s + t.xpReward);
        final remainingTodayXp = questXpLeft + habitXpLeft + todoXpLeft;

        final now = DateTime.now();
        final todayKey = DateTime(now.year, now.month, now.day);
        final earnedTodayXp = provider.hunter.xpHistory[todayKey] ?? 0;
        final totalTodayXp = earnedTodayXp + remainingTodayXp;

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
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // 1. PageHeader + Filled Blue Today's XP Banner (scrolls away cleanly)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const PageHeader(
                          eyebrow: 'QUEST BOARD',
                          title: 'Quests',
                        ),
                        const SizedBox(height: 12),
                        _TodayXpBanner(
                          earnedXp: earnedTodayXp,
                          remainingXp: remainingTodayXp,
                          totalXp: totalTodayXp,
                          questXp: questXpLeft,
                          habitXp: habitXpLeft,
                          todoXp: todoXpLeft,
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Pinned QuickAddBar + Filter Pills
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedControlsDelegate(
                    height: 108,
                    child: Container(
                      color: AppColors.bgDeep,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          QuickAddBar(
                            hintText: 'Quick add a quest...',
                            leadingIcon: Icons.shield_outlined,
                            expandTooltip: 'Add with deadline, rarity & penalty',
                            onSubmit: (text) =>
                                provider.addQuest(Quest(title: text)),
                            onExpand: () => _openForm(context),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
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
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Penalties section
                if (_filterIndex == 1 && penalties.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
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
                        const SizedBox(height: 8),
                        SectionHeader(
                          title: 'ACTIVE QUESTS',
                          subtitle: '${list.length} remaining',
                        ),
                      ]),
                    ),
                  ),

                // 4. Quests list or empty state
                if (list.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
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
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final q = list[i];
                          return QuestCard(
                            key: ValueKey(q.id),
                            quest: q,
                            onTap: () => _openDetail(context, q),
                            onComplete: (q.status == QuestStatus.active ||
                                    q.status == QuestStatus.penalty)
                                ? () => _complete(context, provider, q)
                                : null,
                            onFail: q.status == QuestStatus.active
                                ? () => _fail(context, provider, q)
                                : null,
                            onEdit: () => _openForm(context, quest: q),
                            onDelete: () => _delete(context, provider, q),
                          )
                              .animate(delay: (i * 25).ms)
                              .fadeIn(duration: 200.ms)
                              .slideY(begin: 0.02);
                        },
                        childCount: list.length,
                      ),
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

class _PinnedControlsDelegate extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;

  const _PinnedControlsDelegate({
    required this.height,
    required this.child,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: height, child: child);
  }

  @override
  bool shouldRebuild(covariant _PinnedControlsDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child;
  }
}

class _TodayXpBanner extends StatelessWidget {
  final int earnedXp;
  final int remainingXp;
  final int totalXp;
  final int questXp;
  final int habitXp;
  final int todoXp;

  const _TodayXpBanner({
    required this.earnedXp,
    required this.remainingXp,
    required this.totalXp,
    required this.questXp,
    required this.habitXp,
    required this.todoXp,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalXp > 0 ? (earnedXp / totalXp).clamp(0.0, 1.0) : 0.0;

    const onBanner = Color(0xFF060A13);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, size: 15, color: onBanner),
              const SizedBox(width: 5),
              Text(
                'TODAY\'S XP POOL',
                style: AppTextStyles.systemLabel.copyWith(
                  fontSize: 10,
                  color: onBanner.withAlpha(200),
                ),
              ),
              const Spacer(),
              Text(
                '$earnedXp / $totalXp XP',
                style: AppTextStyles.caption.copyWith(
                  color: onBanner.withAlpha(210),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '+$remainingXp XP',
                style: AppTextStyles.heading1.copyWith(
                  fontSize: 24,
                  color: onBanner,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'remaining today',
                style: AppTextStyles.body.copyWith(
                  color: onBanner.withAlpha(190),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 5,
            width: double.infinity,
            decoration: BoxDecoration(
              color: onBanner.withAlpha(45),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(color: onBanner),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _BannerBreak(label: 'Quests +$questXp'),
              _BannerBreak(label: 'Habits +$habitXp'),
              _BannerBreak(label: 'Todos +$todoXp'),
            ],
          ),
        ],
      ),
    );
  }
}

class _BannerBreak extends StatelessWidget {
  final String label;
  const _BannerBreak({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF060A13).withAlpha(210),
      ),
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
