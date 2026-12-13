import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../utils/share_export_util.dart';

/// Clean, compact overflow menu available on every Quest, Habit, Reminder,
/// Todo, Note, and Inbox item for Copy JSON, Share .txt, Edit, Delete, etc.
class ItemShareMenu extends StatelessWidget {
  final String itemType;
  final String title;
  final Map<String, dynamic> jsonMap;
  final String txtContent;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final List<PopupMenuEntry<String>>? extraItems;
  final ValueChanged<String>? onExtraSelected;
  final Color iconColor;
  final double iconSize;

  const ItemShareMenu({
    super.key,
    required this.itemType,
    required this.title,
    required this.jsonMap,
    required this.txtContent,
    this.onEdit,
    this.onDelete,
    this.extraItems,
    this.onExtraSelected,
    this.iconColor = AppColors.textMuted,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, size: iconSize, color: iconColor),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 180),
      color: AppColors.bgElevated,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderStrong),
      ),
      onSelected: (value) {
        if (value == '_copy_json') {
          ShareExportUtil.copyAsJson(
            context,
            type: itemType,
            jsonMap: jsonMap,
          );
        } else if (value == '_share_txt') {
          ShareExportUtil.shareAsTxtFile(
            context,
            fileNamePrefix: '${itemType}_$title',
            title: title,
            content: txtContent,
          );
        } else if (value == '_edit') {
          onEdit?.call();
        } else if (value == '_delete') {
          onDelete?.call();
        } else {
          onExtraSelected?.call(value);
        }
      },
      itemBuilder: (_) => [
        if (extraItems != null) ...extraItems!,
        const PopupMenuItem(
          value: '_copy_json',
          child: _MenuRow(
            icon: Icons.data_object_rounded,
            label: 'Copy as JSON',
            color: AppColors.primary,
          ),
        ),
        const PopupMenuItem(
          value: '_share_txt',
          child: _MenuRow(
            icon: Icons.description_outlined,
            label: 'Share as .txt',
            color: AppColors.textPrimary,
          ),
        ),
        if (onEdit != null || onDelete != null)
          const PopupMenuDivider(height: 8),
        if (onEdit != null)
          const PopupMenuItem(
            value: '_edit',
            child: _MenuRow(
              icon: Icons.edit_outlined,
              label: 'Edit',
              color: AppColors.textPrimary,
            ),
          ),
        if (onDelete != null)
          const PopupMenuItem(
            value: '_delete',
            child: _MenuRow(
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              color: AppColors.danger,
            ),
          ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MenuRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
