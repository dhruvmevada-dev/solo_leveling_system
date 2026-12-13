import 'package:material_ui/material_ui.dart';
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
    final accent = isPenalty
        ? AppColors.danger
        : isDone
            ? AppColors.success
            : isFailed
                ? AppColors.danger
                : quest.rarityColor;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      borderColor:
          isPenalty ? AppColors.danger.withAlpha(110) : AppColors.border,
      backgroundColor: isPenalty ? AppColors.dangerSoft : AppColors.bgCard,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Accent indicator bar
              Container(
                width: 3,
                height: 36,
                margin: const EdgeInsets.only(top: 2, right: 12),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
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
                            style: TextStyle(
                                fontSize: 13, color: AppColors.danger),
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
          const SizedBox(height: 10),
          // Meta row + Complete button
          Padding(
            padding: const EdgeInsets.only(left: 15, right: 6),
            child: Row(
              children: [
                TagChip(
                  label: quest.rarityLabel,
                  color: quest.rarityColor,
                ),
                const SizedBox(width: 6),
                TagChip(
                  label: '+${quest.xpReward} XP',
                  color: isPenalty ? AppColors.danger : AppColors.primary,
                ),
                if (quest.deadline != null &&
                    (quest.status == QuestStatus.active ||
                        quest.status == QuestStatus.penalty)) ...[
                  const SizedBox(width: 6),
                  TagChip(
                    label: AppFormatters.countdown(quest.deadline!),
                    color: quest.isOverdue || isPenalty
                        ? AppColors.danger
                        : AppColors.textSecondary,
                  ),
                ],
                if (quest.hasPenalty && quest.status == QuestStatus.active) ...[
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 14,
                    color: AppColors.danger,
                  ),
                ],
                const Spacer(),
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
                else if (onComplete != null &&
                    (quest.status == QuestStatus.active ||
                        quest.status == QuestStatus.penalty))
                  InkWell(
                    onTap: onComplete,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isPenalty
                            ? AppColors.dangerSoft
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isPenalty
                              ? AppColors.danger.withAlpha(110)
                              : AppColors.primary.withAlpha(110),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: isPenalty
                                ? AppColors.danger
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Complete',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isPenalty
                                  ? AppColors.danger
                                  : AppColors.primary,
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
    );
  }
}
