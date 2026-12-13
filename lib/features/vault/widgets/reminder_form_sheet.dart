import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/models/reminder.dart';
import '../../../providers/reminder_provider.dart';

class ReminderFormSheet extends StatefulWidget {
  final Reminder? reminder;
  const ReminderFormSheet({super.key, this.reminder});

  @override
  State<ReminderFormSheet> createState() => _ReminderFormSheetState();
}

class _ReminderFormSheetState extends State<ReminderFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _tagsCtrl;
  late ReminderCategory _category;
  late String _emoji;
  late bool _isPinned;

  static const _emojis = ['📌', '💧', '⚡', '🎯', '📖', '🧘', '🔥', '💡'];
  bool get _isEditing => widget.reminder != null;

  @override
  void initState() {
    super.initState();
    final r = widget.reminder;
    _titleCtrl = TextEditingController(text: r?.title ?? '');
    _noteCtrl = TextEditingController(text: r?.note ?? '');
    _tagsCtrl = TextEditingController(text: r?.tags.join(', ') ?? '');
    _category = r?.category ?? ReminderCategory.general;
    _emoji = r?.emoji ?? '📌';
    _isPinned = r?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ReminderProvider>();
    final tags = _tagsCtrl.text
        .split(',')
        .map((s) => s.trim().toUpperCase())
        .where((s) => s.isNotEmpty)
        .toList();

    if (_isEditing) {
      await provider.updateReminder(
        widget.reminder!.copyWith(
          title: _titleCtrl.text.trim(),
          note: _noteCtrl.text.trim(),
          category: _category,
          tags: tags,
          emoji: _emoji,
          isPinned: _isPinned,
        ),
      );
    } else {
      await provider.addReminder(
        Reminder(
          title: _titleCtrl.text.trim(),
          note: _noteCtrl.text.trim(),
          category: _category,
          tags: tags,
          emoji: _emoji,
          isPinned: _isPinned,
          color: AppColors.primary,
        ),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
      decoration: const BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetHandle(),
              Row(
                children: [
                  SystemLabel(
                    _isEditing ? '[ EDIT REMINDER ]' : '[ NEW REMINDER ]',
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      _isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      color: _isPinned ? AppColors.gold : AppColors.textMuted,
                    ),
                    onPressed: () => setState(() => _isPinned = !_isPinned),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleCtrl,
                autofocus: !_isEditing,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                    hintText: 'Reminder title (required)'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 3,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration:
                    const InputDecoration(labelText: 'Details (optional)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tagsCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Custom tags (comma separated, optional)',
                  hintText: 'e.g. WORK, HEALTH, URGENT',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: _emojis.map((e) {
                  final selected = _emoji == e;
                  return GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color:
                            selected ? AppColors.primarySoft : AppColors.bgCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color:
                              selected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Center(
                        child: Text(e, style: const TextStyle(fontSize: 18)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: ReminderCategory.values.map((c) {
                  final selected = _category == c;
                  return ChoiceChip(
                    label: Text(c.label),
                    selected: selected,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: AppColors.bgCard,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    onSelected: (_) => setState(() => _category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Save Changes' : 'Add Reminder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
