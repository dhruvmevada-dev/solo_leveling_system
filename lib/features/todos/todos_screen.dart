import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/item_share_menu.dart';
import '../../core/widgets/quick_add_bar.dart';
import '../../data/models/quest.dart';
import '../../data/models/todo_item.dart';
import '../../providers/todo_provider.dart';
import '../profile/level_up_dialog.dart';

class TodosScreen extends StatelessWidget {
  const TodosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoProvider>(
      builder: (context, provider, _) {
        final pending = provider.pendingTodos;
        final done = provider.completedTodos;

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SystemLabel('[ TO-DO LIST ]', fontSize: 13),
                          const Spacer(),
                          if (done.isNotEmpty)
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () async {
                                final ok = await ConfirmDialog.show(
                                  context,
                                  title: 'Clear completed?',
                                  message:
                                      'Remove all ${done.length} completed todo items?',
                                  confirmLabel: 'Clear',
                                );
                                if (ok) await provider.clearCompleted();
                              },
                              child: const Text('Clear done'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      QuickAddBar(
                        hintText: 'Quick add a todo...',
                        leadingIcon: Icons.add_task_rounded,
                        expandTooltip: 'Add with rarity, date & time',
                        onSubmit: (text) => provider.addTodo(TodoItem(title: text)),
                        onExpand: () => _openForm(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: pending.isEmpty && done.isEmpty
                      ? const EmptyStateView(
                          icon: Icons.check_circle_outline_rounded,
                          title: 'Clear list',
                          subtitle: 'Type above to capture a todo instantly.',
                          accentColor: AppColors.primary,
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                          physics: const BouncingScrollPhysics(),
                          children: [
                            if (pending.isNotEmpty) ...[
                              SectionHeader(
                                title: 'TO DO',
                                subtitle: '${pending.length} pending',
                              ),
                              ...pending.asMap().entries.map(
                                    (e) => _TodoRow(
                                      key: ValueKey(e.value.id),
                                      item: e.value,
                                      onToggle: () =>
                                          _toggle(context, provider, e.value),
                                      onEdit: () =>
                                          _openForm(context, existing: e.value),
                                      onDelete: () =>
                                          provider.deleteTodo(e.value.id),
                                    )
                                        .animate(delay: (e.key * 25).ms)
                                        .fadeIn(duration: 200.ms),
                                  ),
                            ],
                            if (done.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              SectionHeader(
                                title: 'COMPLETED',
                                subtitle: '${done.length} done',
                              ),
                              ...done.map(
                                (item) => _TodoRow(
                                  key: ValueKey(item.id),
                                  item: item,
                                  onToggle: () =>
                                      _toggle(context, provider, item),
                                  onEdit: () =>
                                      _openForm(context, existing: item),
                                  onDelete: () => provider.deleteTodo(item.id),
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggle(
    BuildContext context,
    TodoProvider provider,
    TodoItem item,
  ) async {
    final res = await provider.toggleTodo(item.id);
    if (!context.mounted) return;
    if (res.didLevelUp) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => LevelUpDialog(newLevel: res.newLevel),
      );
    }
  }

  void _openForm(BuildContext context, {TodoItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TodoFormSheet(todo: existing),
    );
  }
}

class _TodoRow extends StatelessWidget {
  final TodoItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TodoRow({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final rColor = item.rarityColor;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
      backgroundColor: item.isDone ? AppColors.bgSecondary : AppColors.bgCard,
      onTap: onEdit,
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                color: item.isDone ? AppColors.success : Colors.transparent,
                border: Border.all(
                  color: item.isDone ? AppColors.success : rColor,
                  width: 1.8,
                ),
              ),
              child: item.isDone
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 14,
                    color: item.isDone
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (item.isDone)
                      const StatusBadge(
                        label: 'Completed',
                        color: AppColors.success,
                        icon: Icons.check_circle_outline_rounded,
                      )
                    else
                      TagChip(label: item.rarityLabel, color: rColor),
                    if (item.dueDate != null)
                      Text(
                        AppFormatters.dateTime(item.dueDate!),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontSize: 11,
                        ),
                      ),
                    if (item.xpReward > 0)
                      Text(
                        '+${item.xpReward} XP',
                        style: AppTextStyles.caption.copyWith(fontSize: 11),
                      ),
                  ],
                ),
              ],
            ),
          ),
          ItemShareMenu(
            itemType: 'todo',
            title: item.title,
            jsonMap: item.toJson(),
            txtContent: item.toTxt(),
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ],
      ),
    );
  }
}

class _TodoFormSheet extends StatefulWidget {
  final TodoItem? todo;
  const _TodoFormSheet({this.todo});

  @override
  State<_TodoFormSheet> createState() => _TodoFormSheetState();
}

class _TodoFormSheetState extends State<_TodoFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _xpCtrl;
  late QuestRarity _rarity;
  DateTime? _dueDate;

  bool get _isEditing => widget.todo != null;

  @override
  void initState() {
    super.initState();
    final t = widget.todo;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _xpCtrl = TextEditingController(text: (t?.xpReward ?? 20).toString());
    _rarity = t?.rarity ?? QuestRarity.common;
    _dueDate = t?.dueDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _xpCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDateTime() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (d == null || !mounted) return;

    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _dueDate ?? DateTime(now.year, now.month, now.day, 18, 0),
      ),
    );
    if (!mounted) return;
    final chosen = t ?? const TimeOfDay(hour: 23, minute: 59);
    setState(() {
      _dueDate = DateTime(d.year, d.month, d.day, chosen.hour, chosen.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TodoProvider>();
    final xp = int.tryParse(_xpCtrl.text.trim()) ?? 20;

    if (_isEditing) {
      await provider.updateTodo(
        widget.todo!.copyWith(
          title: _titleCtrl.text.trim(),
          notes: _notesCtrl.text.trim(),
          rarity: _rarity,
          dueDate: _dueDate,
          xpReward: xp.clamp(0, 1000),
        ),
      );
    } else {
      await provider.addTodo(
        TodoItem(
          title: _titleCtrl.text.trim(),
          notes: _notesCtrl.text.trim(),
          rarity: _rarity,
          dueDate: _dueDate,
          xpReward: xp.clamp(0, 1000),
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
              SystemLabel(_isEditing ? '[ EDIT TODO ]' : '[ NEW TODO ]'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _titleCtrl,
                autofocus: !_isEditing,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration:
                    const InputDecoration(hintText: 'Todo title (required)'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDueDateTime,
                      icon: const Icon(Icons.schedule_rounded, size: 16),
                      label: Text(
                        _dueDate == null
                            ? 'Set date & time'
                            : AppFormatters.dateTime(_dueDate!),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                  if (_dueDate != null) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      onPressed: () => setState(() => _dueDate = null),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      color: AppColors.textMuted,
                    ),
                  ],
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 86,
                    child: TextFormField(
                      controller: _xpCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(labelText: 'XP'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'RARITY',
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 1.4,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: QuestRarity.values.map((r) {
                  final selected = _rarity == r;
                  final rColor = r.color;
                  return GestureDetector(
                    onTap: () => setState(() => _rarity = r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? rColor.withAlpha(36)
                            : AppColors.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? rColor : rColor.withAlpha(70),
                          width: selected ? 1.4 : 1,
                        ),
                      ),
                      child: Text(
                        r.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: selected ? rColor : rColor.withAlpha(180),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Save Changes' : 'Add Todo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
