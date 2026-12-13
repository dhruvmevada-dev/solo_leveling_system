import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_share_menu.dart';
import '../../core/widgets/quick_add_bar.dart';
import '../../data/models/reminder.dart';
import '../../providers/reminder_provider.dart';
import 'widgets/reminder_form_sheet.dart';

class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ReminderProvider>(
      builder: (context, provider, _) {
        final pinned = provider.pinnedReminders;
        final rest = provider.unpinnedReminders;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: QuickAddBar(
                hintText: 'Quick add a reminder...',
                leadingIcon: Icons.push_pin_outlined,
                expandTooltip: 'Add with details, emoji, category & tags',
                onSubmit: (text) => provider.addReminder(Reminder(title: text)),
                onExpand: () => _openForm(context),
              ),
            ),
            Expanded(
              child: pinned.isEmpty && rest.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.push_pin_outlined,
                      title: 'No reminders yet',
                      subtitle: 'Type above to add a reminder or tap tune for tags & details.',
                      accentColor: AppColors.primary,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        if (pinned.isNotEmpty) ...[
                          const SectionHeader(title: 'PINNED'),
                          ...pinned.map((r) => _ReminderCard(
                                key: ValueKey(r.id),
                                reminder: r,
                                onTap: () => _openForm(context, reminder: r),
                                onPin: () => provider.togglePin(r.id),
                                onDelete: () => provider.deleteReminder(r.id),
                              )),
                          const SizedBox(height: 12),
                        ],
                        if (rest.isNotEmpty) ...[
                          SectionHeader(
                            title: 'REMINDERS',
                            subtitle: '${rest.length}',
                          ),
                          ...rest.asMap().entries.map(
                                (e) => _ReminderCard(
                                  key: ValueKey(e.value.id),
                                  reminder: e.value,
                                  onTap: () => _openForm(context, reminder: e.value),
                                  onPin: () => provider.togglePin(e.value.id),
                                  onDelete: () => provider.deleteReminder(e.value.id),
                                ).animate(delay: (e.key * 25).ms).fadeIn(duration: 200.ms),
                              ),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  void _openForm(BuildContext context, {Reminder? reminder}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReminderFormSheet(reminder: reminder),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onDelete;

  const _ReminderCard({
    super.key,
    required this.reminder,
    required this.onTap,
    required this.onPin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      borderColor:
          reminder.isPinned ? AppColors.gold.withAlpha(110) : AppColors.border,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(reminder.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: AppTextStyles.cardTitle,
                ),
                if (reminder.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    reminder.note,
                    style: AppTextStyles.body.copyWith(fontSize: 12.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    TagChip(
                      label: reminder.categoryLabel,
                      color: AppColors.textMuted,
                    ),
                    ...reminder.tags.map(
                      (t) => TagChip(label: t, color: AppColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ItemShareMenu(
            itemType: 'reminder',
            title: reminder.title,
            jsonMap: reminder.toJson(),
            txtContent: reminder.toTxt(),
            onEdit: onTap,
            onDelete: onDelete,
            extraItems: [
              PopupMenuItem(
                value: '_pin',
                child: Row(
                  children: [
                    Icon(
                      reminder.isPinned
                          ? Icons.push_pin_outlined
                          : Icons.push_pin_rounded,
                      size: 17,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      reminder.isPinned ? 'Unpin' : 'Pin',
                      style: const TextStyle(fontSize: 13, color: AppColors.gold),
                    ),
                  ],
                ),
              ),
            ],
            onExtraSelected: (v) {
              if (v == '_pin') onPin();
            },
          ),
        ],
      ),
    );
  }
}
