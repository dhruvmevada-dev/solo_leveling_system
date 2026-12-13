import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/models/quest.dart';
import '../../../providers/quest_provider.dart';

class QuestFormSheet extends StatefulWidget {
  final Quest? quest;
  const QuestFormSheet({super.key, this.quest});

  @override
  State<QuestFormSheet> createState() => _QuestFormSheetState();
}

class _QuestFormSheetState extends State<QuestFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _xpCtrl;
  late final TextEditingController _tagsCtrl;
  late final TextEditingController _penaltyDescCtrl;
  late final TextEditingController _penaltyXpCtrl;

  late QuestRarity _rarity;
  DateTime? _deadline;
  bool _hasPenalty = false;
  bool _showMore = false;

  bool get _isEditing => widget.quest != null;

  @override
  void initState() {
    super.initState();
    final q = widget.quest;
    _titleCtrl = TextEditingController(text: q?.title ?? '');
    _descCtrl = TextEditingController(text: q?.description ?? '');
    _xpCtrl = TextEditingController(text: q?.xpReward.toString() ?? '100');
    _tagsCtrl = TextEditingController(text: q?.tags.join(', ') ?? '');
    _penaltyDescCtrl = TextEditingController(text: q?.penaltyDescription ?? '');
    _penaltyXpCtrl =
        TextEditingController(text: q?.penaltyXp?.toString() ?? '');
    _rarity = q?.rarity ?? QuestRarity.common;
    _deadline = q?.deadline;
    _hasPenalty = q?.hasPenalty ?? false;
    _showMore = _isEditing;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _xpCtrl.dispose();
    _tagsCtrl.dispose();
    _penaltyDescCtrl.dispose();
    _penaltyXpCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _deadline ?? DateTime(now.year, now.month, now.day, 23, 59),
      ),
    );
    if (!mounted) return;
    final t = pickedTime ?? const TimeOfDay(hour: 23, minute: 59);
    setState(() {
      _deadline = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        t.hour,
        t.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<QuestProvider>();

    final xp = int.tryParse(_xpCtrl.text.trim()) ?? 100;
    final tags = _tagsCtrl.text
        .split(',')
        .map((s) => s.trim().toUpperCase())
        .where((s) => s.isNotEmpty)
        .toList();
    final penaltyXp = int.tryParse(_penaltyXpCtrl.text.trim());
    final penaltyDesc = _penaltyDescCtrl.text.trim();

    if (_isEditing) {
      await provider.updateQuest(
        widget.quest!.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          xpReward: xp.clamp(0, 100000),
          rarity: _rarity,
          deadline: _deadline,
          tags: tags,
          hasPenalty: _hasPenalty,
          penaltyDescription:
              _hasPenalty && penaltyDesc.isNotEmpty ? penaltyDesc : null,
          penaltyXp: _hasPenalty ? penaltyXp : null,
        ),
      );
    } else {
      await provider.addQuest(
        Quest(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          xpReward: xp.clamp(0, 100000),
          rarity: _rarity,
          deadline: _deadline,
          tags: tags,
          hasPenalty: _hasPenalty,
          penaltyDescription:
              _hasPenalty && penaltyDesc.isNotEmpty ? penaltyDesc : null,
          penaltyXp: _hasPenalty ? penaltyXp : null,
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
                      _isEditing ? '[ EDIT QUEST ]' : '[ QUICK QUEST ]'),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => setState(() => _showMore = !_showMore),
                    icon: Icon(
                      _showMore
                          ? Icons.expand_less_rounded
                          : Icons.tune_rounded,
                      size: 16,
                    ),
                    label: Text(_showMore ? 'Less' : 'More options'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Only required field!
              TextFormField(
                controller: _titleCtrl,
                autofocus: !_isEditing,
                style:
                    const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'What is your quest? (required)',
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Enter a quest title'
                    : null,
              ),
              const SizedBox(height: 12),

              // Quick deadline toggle row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDeadline,
                      icon: const Icon(Icons.schedule_rounded, size: 16),
                      label: Text(
                        _deadline == null
                            ? 'No deadline'
                            : AppFormatters.dateTime(_deadline!),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                  ),
                  if (_deadline != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => setState(() => _deadline = null),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      color: AppColors.textMuted,
                    ),
                  ],
                ],
              ),

              // Optional expanded details
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: _showMore
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 3,
                            style:
                                const TextStyle(color: AppColors.textPrimary),
                            decoration: const InputDecoration(
                              labelText: 'Description (optional)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _xpCtrl,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: const InputDecoration(
                                    labelText: 'XP Reward',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _tagsCtrl,
                                  style: const TextStyle(
                                      color: AppColors.textPrimary),
                                  decoration: const InputDecoration(
                                    labelText: 'Tags (comma sep)',
                                  ),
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
                                      color: selected
                                          ? rColor
                                          : rColor.withAlpha(70),
                                      width: selected ? 1.4 : 1,
                                    ),
                                  ),
                                  child: Text(
                                    r.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? rColor
                                          : rColor.withAlpha(180),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 10),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _hasPenalty,
                            onChanged: (v) => setState(() => _hasPenalty = v),
                            title: const Text(
                              'Enable penalty on failure',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (_hasPenalty) ...[
                            TextFormField(
                              controller: _penaltyDescCtrl,
                              style:
                                  const TextStyle(color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Penalty task (optional)',
                                hintText: 'e.g. 50 pushups',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _penaltyXpCtrl,
                              keyboardType: TextInputType.number,
                              style:
                                  const TextStyle(color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'XP deducted on fail (optional)',
                                hintText: 'e.g. 50',
                              ),
                            ),
                          ],
                        ],
                      )
                    : const SizedBox.shrink(),
              ),

              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Save Changes' : 'Add Quest'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
