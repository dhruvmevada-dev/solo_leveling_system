import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_share_menu.dart';
import '../../core/widgets/quick_add_bar.dart';
import '../../data/models/note_item.dart';
import '../../providers/note_provider.dart';
import 'widgets/note_form_sheet.dart';

class NotesView extends StatelessWidget {
  const NotesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NoteProvider>(
      builder: (context, provider, _) {
        final pinned = provider.pinnedNotes;
        final others = provider.otherNotes;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: QuickAddBar(
                hintText: 'Quick add a note...',
                leadingIcon: Icons.sticky_note_2_outlined,
                expandTooltip: 'Add with body, tags & pin',
                onSubmit: (text) => provider.addNote(NoteItem(title: text)),
                onExpand: () => _openForm(context),
              ),
            ),
            Expanded(
              child: pinned.isEmpty && others.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.sticky_note_2_outlined,
                      title: 'No notes yet',
                      subtitle: 'Type above to save an idea or tap tune for more options.',
                      accentColor: AppColors.primary,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        if (pinned.isNotEmpty) ...[
                          const SectionHeader(title: 'PINNED'),
                          ...pinned.map((n) => _NoteCard(
                                key: ValueKey(n.id),
                                note: n,
                                onTap: () => _openForm(context, note: n),
                                onPin: () => provider.togglePin(n.id),
                                onDelete: () => provider.deleteNote(n.id),
                              )),
                          const SizedBox(height: 12),
                        ],
                        if (others.isNotEmpty) ...[
                          SectionHeader(
                            title: 'NOTES',
                            subtitle: '${others.length}',
                          ),
                          ...others.asMap().entries.map(
                                (e) => _NoteCard(
                                  key: ValueKey(e.value.id),
                                  note: e.value,
                                  onTap: () => _openForm(context, note: e.value),
                                  onPin: () => provider.togglePin(e.value.id),
                                  onDelete: () => provider.deleteNote(e.value.id),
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

  void _openForm(BuildContext context, {NoteItem? note}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NoteFormSheet(note: note),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final NoteItem note;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onDelete;

  const _NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onPin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      borderColor: note.isPinned ? AppColors.gold.withAlpha(110) : AppColors.border,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (note.isPinned) ...[
                const Icon(Icons.push_pin_rounded, size: 14, color: AppColors.gold),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  note.title,
                  style: AppTextStyles.cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ItemShareMenu(
                itemType: 'note',
                title: note.title,
                jsonMap: note.toJson(),
                txtContent: note.toTxt(),
                onEdit: onTap,
                onDelete: onDelete,
                extraItems: [
                  PopupMenuItem(
                    value: '_pin',
                    child: Row(
                      children: [
                        Icon(
                          note.isPinned
                              ? Icons.push_pin_outlined
                              : Icons.push_pin_rounded,
                          size: 17,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          note.isPinned ? 'Unpin' : 'Pin',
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
          if (note.content.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              note.content,
              style: AppTextStyles.body.copyWith(fontSize: 12.5),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              ...note.tags.take(3).map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: TagChip(label: t, color: AppColors.primary),
                    ),
                  ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  AppFormatters.relativeTime(note.updatedAt),
                  style: AppTextStyles.caption,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
