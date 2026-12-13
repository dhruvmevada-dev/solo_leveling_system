import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../providers/inbox_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/reminder_provider.dart';
import 'inbox_view.dart';
import 'notes_view.dart';
import 'reminders_view.dart';

/// Unified clean tab housing Inbox (Quickies & Links), Notes, and Reminders.
class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final inboxCount = context.watch<InboxProvider>().activeItems.length;
    final notesCount = context.watch<NoteProvider>().notes.length;
    final remCount = context.watch<ReminderProvider>().reminders.length;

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
                    eyebrow: 'CAPTURE & REFERENCE',
                    title: 'Knowledge Vault',
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SegmentBtn(
                          label: 'Inbox ($inboxCount)',
                          icon: Icons.bolt_rounded,
                          selected: _index == 0,
                          onTap: () => setState(() => _index = 0),
                        ),
                        const SizedBox(width: 8),
                        _SegmentBtn(
                          label: 'Notes ($notesCount)',
                          icon: Icons.sticky_note_2_outlined,
                          selected: _index == 1,
                          onTap: () => setState(() => _index = 1),
                        ),
                        const SizedBox(width: 8),
                        _SegmentBtn(
                          label: 'Reminders ($remCount)',
                          icon: Icons.push_pin_outlined,
                          selected: _index == 2,
                          onTap: () => setState(() => _index = 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: const [
                  InboxView(),
                  NotesView(),
                  RemindersView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentBtn({
    required this.label,
    required this.icon,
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
          color: selected ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary.withAlpha(110) : AppColors.border,
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
