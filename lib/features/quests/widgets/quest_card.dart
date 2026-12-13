import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/item_share_menu.dart';
import '../../../data/models/quest.dart';

class QuestCard extends StatelessWidget {
  final Quest quest;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onFail;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const QuestCard({
    super.key,
    required this.quest,
    this.onTap,
    this.onComplete,
    this.onFail,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isPenalty = quest.status == QuestStatus.penalty;
    final isDone = quest.status == QuestStatus.completed;
    final isFailed = quest.status == QuestStatus.failed;
    final canComplete = (quest.status == QuestStatus.active || isPenalty) &&
        onComplete != null;
    final circleColor = isDone
        ? AppColors.success
        : isFailed || isPenalty
            ? AppColors.danger
            : quest.rarityColor;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      borderColor:
          isPenalty ? AppColors.danger.withAlpha(110) : AppColors.border,
      backgroundColor: isPenalty ? AppColors.dangerSoft : AppColors.bgCard,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rounded circle completion toggle (consistent with Habits & Todos)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: GestureDetector(
              onTap: canComplete ? onComplete : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone
                      ? AppColors.successSoft
                      : isFailed
                          ? AppColors.dangerSoft
                          : Colors.transparent,
                  border: Border.all(
                    color: circleColor,
                    width: 1.8,
                  ),
                ),
                child: isDone
                    ? const Icon(Icons.check_rounded,
                        size: 15, color: AppColors.success)
                    : isFailed
                        ? const Icon(Icons.close_rounded,
                            size: 15, color: AppColors.danger)
                        : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quest.title,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: isDone
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (quest.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    quest.description,
                    style: AppTextStyles.body.copyWith(fontSize: 12.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (isDone)
                      const StatusBadge(
                        label: 'Completed',
                        color: AppColors.success,
                        icon: Icons.check_circle_outline_rounded,
                      )
                    else if (isFailed)
                      const StatusBadge(
                        label: 'Failed',
                        color: AppColors.danger,
                        icon: Icons.cancel_outlined,
                      )
                    else
                      TagChip(
                        label: quest.rarityLabel,
                        color: quest.rarityColor,
                      ),
                    TagChip(
                      label: '+${quest.xpReward} XP',
                      color: isPenalty ? AppColors.danger : AppColors.primary,
                    ),
                    if (quest.deadline != null &&
                        (quest.status == QuestStatus.active || isPenalty))
                      TagChip(
                        label: AppFormatters.countdown(quest.deadline!),
                        color: quest.isOverdue || isPenalty
                            ? AppColors.danger
                            : AppColors.textSecondary,
                      ),
                    if (quest.hasPenalty && quest.status == QuestStatus.active)
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: AppColors.danger,
                      ),
                  ],
                ),
              ],
            ),
          ),
          ItemShareMenu(
            itemType: 'quest',
            title: quest.title,
            jsonMap: quest.toJson(),
            txtContent: quest.toTxt(),
            onEdit: onEdit,
            onDelete: onDelete,
            extraItems: [
              if (onFail != null && quest.status == QuestStatus.active)
                const PopupMenuItem(
                  value: '_fail',
                  child: Row(
                    children: [
                      Icon(Icons.close_rounded,
                          size: 17, color: AppColors.danger),
                      SizedBox(width: 10),
                      Text(
                        'Mark Failed',
                        style: TextStyle(fontSize: 13, color: AppColors.danger),
                      ),
                    ],
                  ),
                ),
            ],
            onExtraSelected: (v) {
              if (v == '_fail') onFail?.call();
            },
          ),
        ],
      ),
    );
  }
}
