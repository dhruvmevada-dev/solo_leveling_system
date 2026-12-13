import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_share_menu.dart';
import '../../core/widgets/quick_add_bar.dart';
import '../../data/models/inbox_item.dart';
import '../../providers/inbox_provider.dart';

class InboxView extends StatelessWidget {
  const InboxView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<InboxProvider>(
      builder: (context, provider, _) {
        final items = provider.activeItems;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: QuickAddBar(
                hintText: 'Drop a thought or paste a link (Instagram, web)...',
                leadingIcon: Icons.link_rounded,
                onSubmit: (text) => provider.addQuickie(text),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.bolt_rounded,
                      title: 'Inbox is empty',
                      subtitle:
                          'Save quick thoughts, ideas, or links from anywhere to review later.',
                      accentColor: AppColors.primary,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      physics: const BouncingScrollPhysics(),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
                        return _InboxCard(
                          key: ValueKey(item.id),
                          item: item,
                          onOpenLink: item.hasLink
                              ? () => _openUrl(context, item.url!)
                              : null,
                          onEdit: () => _editItem(context, provider, item),
                          onDelete: () => provider.deleteItem(item.id),
                        ).animate(delay: (i * 25).ms).fadeIn(duration: 200.ms);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      await Clipboard.setData(ClipboardData(text: url));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not open link — copied to clipboard.')),
      );
    }
  }

  void _editItem(BuildContext context, InboxProvider provider, InboxItem item) {
    final ctrl = TextEditingController(text: item.content);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const SystemLabel('[ EDIT QUICKIE ]'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(hintText: 'Note or link'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = ctrl.text.trim();
              if (text.isNotEmpty) {
                await provider.updateItem(
                  item.copyWith(
                    content: text,
                    url: AppFormatters.extractFirstUrl(text),
                  ),
                );
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _InboxCard extends StatelessWidget {
  final InboxItem item;
  final VoidCallback? onOpenLink;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _InboxCard({
    super.key,
    required this.item,
    this.onOpenLink,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 10),
      onTap: onOpenLink ?? onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.content,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                  ),
                ),
              ),
              ItemShareMenu(
                itemType: 'inbox',
                title: item.displayLabel,
                jsonMap: item.toJson(),
                txtContent: item.toTxt(),
                onEdit: onEdit,
                onDelete: onDelete,
                extraItems: [
                  if (item.hasLink)
                    const PopupMenuItem(
                      value: '_open',
                      child: Row(
                        children: [
                          Icon(Icons.open_in_new_rounded,
                              size: 17, color: AppColors.primary),
                          SizedBox(width: 10),
                          Text('Open link',
                              style: TextStyle(
                                  fontSize: 13, color: AppColors.primary)),
                        ],
                      ),
                    ),
                ],
                onExtraSelected: (v) {
                  if (v == '_open') onOpenLink?.call();
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TagChip(
                label: item.displayLabel,
                color: item.hasLink ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                AppFormatters.relativeTime(item.createdAt),
                style: AppTextStyles.caption,
              ),
              const Spacer(),
              if (item.hasLink)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.open_in_new_rounded,
                    size: 14,
                    color: AppColors.primary.withAlpha(190),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
