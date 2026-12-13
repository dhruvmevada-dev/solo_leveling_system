import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/share_export_util.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models/quest.dart';
import '../../providers/quest_provider.dart';
import '../profile/level_up_dialog.dart';
import 'widgets/quest_form_sheet.dart';

class QuestDetailScreen extends StatelessWidget {
  final String questId;
  const QuestDetailScreen({super.key, required this.questId});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuestProvider>(
      builder: (context, provider, _) {
        final idx = provider.quests.indexWhere((q) => q.id == questId);
        if (idx == -1) {
          return Scaffold(
            backgroundColor: AppColors.bgDeep,
            appBar: AppBar(),
            body: const EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'Quest not found',
              subtitle: 'It may have been deleted.',
            ),
          );
        }
        final quest = provider.quests[idx];
        final isPenalty = quest.status == QuestStatus.penalty;

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: IfritAuraBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
            title: SystemLabel(
              isPenalty ? '[ PENALTY QUEST ]' : '[ QUEST DETAILS ]',
              color: isPenalty ? AppColors.danger : AppColors.primary,
            ),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => QuestFormSheet(quest: quest),
                ),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.danger),
                onPressed: () async {
                  final ok = await ConfirmDialog.show(
                    context,
                    title: 'Delete quest?',
                    message: 'This action cannot be undone.',
                  );
                  if (ok && context.mounted) {
                    await provider.deleteQuest(quest.id);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              GlassCard(
                borderColor: isPenalty
                    ? AppColors.danger.withAlpha(110)
                    : AppColors.border,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        TagChip(
                            label: quest.rarityLabel, color: quest.rarityColor),
                        TagChip(
                          label: quest.status.name.toUpperCase(),
                          color: quest.statusColor,
                        ),
                        TagChip(
                          label: '+${quest.xpReward} XP',
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(quest.title, style: AppTextStyles.heading1),
                    if (quest.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(quest.description, style: AppTextStyles.body),
                    ],
                    if (quest.deadline != null) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: quest.isOverdue || isPenalty
                                ? AppColors.danger
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Due ${AppFormatters.dateTime(quest.deadline!)} (${AppFormatters.countdown(quest.deadline!)})',
                            style: AppTextStyles.caption.copyWith(
                              color: quest.isOverdue || isPenalty
                                  ? AppColors.danger
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (quest.tags.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 6,
                        children: quest.tags
                            .map((t) =>
                                TagChip(label: t, color: AppColors.textMuted))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              if (quest.hasPenalty || isPenalty) ...[
                const SizedBox(height: 12),
                GlassCard(
                  backgroundColor: AppColors.dangerSoft,
                  borderColor: AppColors.danger.withAlpha(90),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              size: 16, color: AppColors.danger),
                          SizedBox(width: 6),
                          SystemLabel('[ PENALTY INFO ]',
                              color: AppColors.danger),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (isPenalty)
                        Text(
                          'Tier ${quest.penaltyTier} • Expires with -${quest.xpPenaltyOnExpiry} XP loss.',
                          style: AppTextStyles.body
                              .copyWith(color: AppColors.textPrimary),
                        )
                      else ...[
                        if (quest.penaltyDescription != null &&
                            quest.penaltyDescription!.isNotEmpty)
                          Text(
                            'Task: ${quest.penaltyDescription}',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.textPrimary),
                          ),
                        if (quest.penaltyXp != null && quest.penaltyXp! > 0)
                          Text(
                            'XP Penalty: -${quest.penaltyXp} XP',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.danger),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              // Share actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ShareExportUtil.copyAsJson(
                        context,
                        type: 'quest',
                        jsonMap: quest.toJson(),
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
                        fileNamePrefix: 'quest_${quest.title}',
                        title: quest.title,
                        content: quest.toTxt(),
                      ),
                      icon: const Icon(Icons.description_outlined, size: 17),
                      label: const Text('Share .txt'),
                    ),
                  ),
                ],
              ),
              if (quest.status == QuestStatus.active ||
                  quest.status == QuestStatus.penalty) ...[
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () async {
                    final res = await provider.completeQuest(quest.id);
                    if (!context.mounted) return;
                    if (res.didLevelUp) {
                      await showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => LevelUpDialog(newLevel: res.newLevel),
                      );
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Complete Quest'),
                ),
                if (!isPenalty) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await ConfirmDialog.show(
                        context,
                        title: 'Mark quest as failed?',
                        message:
                            'If this quest has a penalty, it will be triggered now.',
                        confirmLabel: 'Mark Failed',
                      );
                      if (ok) {
                        await provider.failQuest(quest.id);
                        if (context.mounted) Navigator.pop(context);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: BorderSide(color: AppColors.danger.withAlpha(110)),
                    ),
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Mark Failed'),
                  ),
                ],
              ],
            ],
          ),
        ),
        ),
        );
      },
    );
  }
}
