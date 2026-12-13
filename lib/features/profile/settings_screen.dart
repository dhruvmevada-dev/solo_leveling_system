import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/share_export_util.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/services/csv_storage_service.dart';
import '../../providers/habit_provider.dart';
import '../../providers/inbox_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/quest_provider.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/todo_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final CsvStorageService _storage = CsvStorageService();
  int _fileSize = 0;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    final size = await _storage.getCsvFileSizeBytes();
    if (mounted) setState(() => _fileSize = size);
  }

  @override
  Widget build(BuildContext context) {
    final counts = _storage.counts;
    final migration = _storage.migrationSummary;

    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: IfritAuraBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: const SystemLabel('[ SETTINGS & BACKUP ]', fontSize: 13)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // CSV Storage & Backup Section
          const SectionHeader(title: 'CSV STORAGE & BACKUP'),
          GlassCard(
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.table_chart_outlined,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        CsvStorageService.csvFileName,
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                      ),
                    ),
                    TagChip(
                      label: _formatBytes(_fileSize),
                      color: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'All data is read from and saved directly to this single CSV file. '
                  'No SharedPreferences writes are used.',
                  style: AppTextStyles.caption.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: counts.entries
                      .map((e) => TagChip(
                            label: '${e.key}: ${e.value}',
                            color: AppColors.textSecondary,
                          ))
                      .toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _exportCsv,
                        icon: const Icon(Icons.upload_file_rounded, size: 17),
                        label: const Text('Export CSV'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _importCsv,
                        icon: const Icon(Icons.download_rounded, size: 17),
                        label: const Text('Import CSV'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (migration.hasLegacyPrefsRemaining)
            GlassCard(
              margin: const EdgeInsets.only(bottom: 14),
              backgroundColor: AppColors.goldSoft,
              borderColor: AppColors.gold.withAlpha(90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.shield_outlined,
                          size: 17, color: AppColors.gold),
                      SizedBox(width: 8),
                      Text(
                        'Legacy Data Backup Found',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your old SharedPreferences data was preserved as a safety backup. '
                    'Once you export your CSV and verify everything looks right, you can clear it.',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _clearLegacyPrefs,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: AppColors.gold,
                    ),
                    child: const Text('Clear old SharedPreferences copy'),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),
          const SectionHeader(title: 'PROFILE'),
          _Tile(
            icon: Icons.person_outline_rounded,
            title: 'Edit Hunter Name',
            subtitle: context.read<QuestProvider>().hunter.name,
            onTap: _editName,
          ),
          _Tile(
            icon: Icons.badge_outlined,
            title: 'Edit Hunter Title',
            subtitle: context.read<QuestProvider>().hunter.title ?? 'None set',
            onTap: _editTitle,
          ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'SAMPLE DATA'),
          if (_storage.hasSampleData)
            _Tile(
              icon: Icons.cleaning_services_outlined,
              title: 'Delete Sample Data',
              subtitle:
                  'Remove ${_storage.sampleDataCount} sample items (keeps your own data)',
              color: AppColors.gold,
              onTap: _deleteSampleData,
            )
          else
            _Tile(
              icon: Icons.auto_awesome_outlined,
              title: 'Load Sample Data',
              subtitle: 'Add 5 sample items per module to preview the UI',
              color: AppColors.primary,
              onTap: _loadSampleData,
            ),

          const SizedBox(height: 16),
          const SectionHeader(title: 'DANGER ZONE'),
          _Tile(
            icon: Icons.delete_sweep_outlined,
            title: 'Reset All Data',
            subtitle: 'Clear all items in the CSV file',
            color: AppColors.danger,
            onTap: _resetAll,
          ),
        ],
      ),
        ),
      ),
    );
  }

  Future<void> _exportCsv() async {
    final file = await _storage.getExportableCsvFile();
    if (!mounted) return;
    await ShareExportUtil.shareFile(
      context,
      file: file,
      subject: 'Solo System Backup (${CsvStorageService.csvFileName})',
      mimeType: 'text/csv',
    );
  }

  Future<void> _importCsv() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Import CSV backup?',
      message:
          'This will replace your current in-app data with the selected CSV file.',
      confirmLabel: 'Choose File',
      confirmColor: AppColors.primary,
    );
    if (!confirmed || !mounted) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result == null || result.files.single.path == null || !mounted) return;

    final raw = await File(result.files.single.path!).readAsString();
    final importRes = await _storage.importFromCsvContent(raw);
    if (!mounted) return;

    if (importRes.success) {
      await Future.wait([
        context.read<QuestProvider>().reloadFromStorage(),
        context.read<HabitProvider>().reloadFromStorage(),
        context.read<ReminderProvider>().reloadFromStorage(),
        context.read<TodoProvider>().reloadFromStorage(),
        context.read<NoteProvider>().reloadFromStorage(),
        context.read<InboxProvider>().reloadFromStorage(),
      ]);
      await _loadMeta();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Restored ${importRes.total} records from CSV!'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(importRes.message)),
      );
    }
  }

  Future<void> _clearLegacyPrefs() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Clear legacy backup?',
      message:
          'Only do this after confirming your data is safely migrated and exported as CSV.',
      confirmLabel: 'Clear',
      confirmColor: AppColors.gold,
    );
    if (!ok) return;
    await _storage.clearLegacySharedPrefs();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Old SharedPreferences backup cleared.')),
      );
    }
  }

  void _editName() {
    final ctrl =
        TextEditingController(text: context.read<QuestProvider>().hunter.name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const SystemLabel('[ EDIT NAME ]'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(hintText: 'Hunter name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                context
                    .read<QuestProvider>()
                    .updateHunterName(ctrl.text.trim());
                setState(() {});
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editTitle() {
    final ctrl = TextEditingController(
        text: context.read<QuestProvider>().hunter.title ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const SystemLabel('[ EDIT TITLE ]'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(hintText: 'e.g. Shadow Monarch'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              context.read<QuestProvider>().updateHunterTitle(
                    ctrl.text.trim().isEmpty ? null : ctrl.text.trim(),
                  );
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSampleData() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Delete sample data?',
      message:
          'Removes all ${_storage.sampleDataCount} preloaded sample items across Quests, Habits, Todos, Notes, Reminders, and Inbox. Your own items are kept.',
      confirmLabel: 'Delete Sample Data',
      confirmColor: AppColors.gold,
    );
    if (!ok || !mounted) return;

    final removed = await _storage.deleteSampleData();
    if (!mounted) return;
    await _reloadAllProviders();
    await _loadMeta();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed $removed sample items.')),
    );
  }

  Future<void> _loadSampleData() async {
    await _storage.loadSampleData();
    if (!mounted) return;
    await _reloadAllProviders();
    await _loadMeta();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Loaded 5 sample items per module.')),
    );
  }

  Future<void> _reloadAllProviders() async {
    await Future.wait([
      context.read<QuestProvider>().reloadFromStorage(),
      context.read<HabitProvider>().reloadFromStorage(),
      context.read<ReminderProvider>().reloadFromStorage(),
      context.read<TodoProvider>().reloadFromStorage(),
      context.read<NoteProvider>().reloadFromStorage(),
      context.read<InboxProvider>().reloadFromStorage(),
    ]);
  }

  Future<void> _resetAll() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Reset all data?',
      message:
          'This clears all quests, habits, todos, notes, reminders, inbox items, and XP.',
      confirmLabel: 'Reset All',
    );
    if (!ok || !mounted) return;

    await _storage.clearAll();
    if (!mounted) return;
    await Future.wait([
      context.read<QuestProvider>().reloadFromStorage(),
      context.read<HabitProvider>().reloadFromStorage(),
      context.read<ReminderProvider>().reloadFromStorage(),
      context.read<TodoProvider>().reloadFromStorage(),
      context.read<NoteProvider>().reloadFromStorage(),
      context.read<InboxProvider>().reloadFromStorage(),
    ]);
    await _loadMeta();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All data reset.')),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? color;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.primary;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 14,
                    color: color ?? AppColors.textPrimary,
                  ),
                ),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
