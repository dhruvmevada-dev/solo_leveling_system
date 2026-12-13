import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/quest.dart';
import '../../../providers/habit_provider.dart';

class HabitFormSheet extends StatefulWidget {
  final Habit? habit;
  const HabitFormSheet({super.key, this.habit});

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _xpCtrl;
  late final TextEditingController _tagsCtrl;
  late final TextEditingController _everyNDaysCtrl;
  late final TextEditingController _penaltyDescCtrl;
  late final TextEditingController _penaltyXpCtrl;

  late RepeatFrequency _frequency;
  late List<int> _weekdays;
  late QuestRarity _rarity;
  late bool _hasPenalty;
  bool _customByInterval = false; // false = pick weekdays, true = every N days
  bool _showMore = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    _titleCtrl = TextEditingController(text: h?.title ?? '');
    _descCtrl = TextEditingController(text: h?.description ?? '');
    _xpCtrl = TextEditingController(text: h?.xpReward.toString() ?? '50');
    _tagsCtrl = TextEditingController(text: h?.tags.join(', ') ?? '');
    _everyNDaysCtrl = TextEditingController(
      text: (h?.repeatConfig.everyNDays ?? 2).toString(),
    );
    _penaltyDescCtrl = TextEditingController(text: h?.penaltyDescription ?? '');
    _penaltyXpCtrl =
        TextEditingController(text: h?.penaltyXpDeduction?.toString() ?? '');
    _frequency = h?.repeatConfig.frequency ?? RepeatFrequency.daily;
    _weekdays = List<int>.from(h?.repeatConfig.weekdays ?? [1, 2, 3, 4, 5, 6, 7]);
    _rarity = h?.rarity ?? QuestRarity.common;
    _hasPenalty = h?.hasPenalty ?? false;
    _customByInterval =
        _frequency == RepeatFrequency.custom && (h?.repeatConfig.everyNDays ?? 0) > 1;
    _showMore = _isEditing;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _xpCtrl.dispose();
    _tagsCtrl.dispose();
    _everyNDaysCtrl.dispose();
    _penaltyDescCtrl.dispose();
    _penaltyXpCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<HabitProvider>();

    final xp = int.tryParse(_xpCtrl.text.trim()) ?? 50;
    final tags = _tagsCtrl.text
        .split(',')
        .map((s) => s.trim().toUpperCase())
        .where((s) => s.isNotEmpty)
        .toList();

    final int? intervalDays =
        (_frequency == RepeatFrequency.custom && _customByInterval)
            ? (int.tryParse(_everyNDaysCtrl.text.trim()) ?? 2).clamp(2, 365)
            : null;

    final repeat = RepeatConfig(
      frequency: _frequency,
      weekdays: _weekdays.isEmpty ? [1, 2, 3, 4, 5, 6, 7] : _weekdays,
      everyNDays: intervalDays,
    );
    final penaltyDesc = _penaltyDescCtrl.text.trim();
    final penaltyXp = int.tryParse(_penaltyXpCtrl.text.trim());

    if (_isEditing) {
      await provider.updateHabit(
        widget.habit!.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          xpReward: xp.clamp(0, 10000),
          rarity: _rarity,
          tags: tags,
          repeatConfig: repeat,
          hasPenalty: _hasPenalty,
          penaltyDescription:
              _hasPenalty && penaltyDesc.isNotEmpty ? penaltyDesc : null,
          penaltyXpDeduction: _hasPenalty ? penaltyXp : null,
        ),
      );
    } else {
      await provider.addHabit(
        Habit(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          xpReward: xp.clamp(0, 10000),
          rarity: _rarity,
          tags: tags,
          repeatConfig: repeat,
          hasPenalty: _hasPenalty,
          penaltyDescription:
              _hasPenalty && penaltyDesc.isNotEmpty ? penaltyDesc : null,
          penaltyXpDeduction: _hasPenalty ? penaltyXp : null,
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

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
                  SystemLabel(_isEditing ? '[ EDIT HABIT ]' : '[ QUICK HABIT ]'),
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
              TextFormField(
                controller: _titleCtrl,
                autofocus: !_isEditing,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Habit name (required)',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter a habit name' : null,
              ),
              const SizedBox(height: 12),

              // Daily / Weekly / Monthly / Custom
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: RepeatFrequency.values.map((f) {
                  final selected = _frequency == f;
                  return ChoiceChip(
                    label: Text(f.name.toUpperCase()),
                    selected: selected,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: AppColors.bgCard,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color:
                          selected ? AppColors.primary : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    onSelected: (_) => setState(() => _frequency = f),
                  );
                }).toList(),
              ),

              if (_frequency == RepeatFrequency.custom) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Specific Days'),
                      selected: !_customByInterval,
                      selectedColor: AppColors.successSoft,
                      backgroundColor: AppColors.bgCard,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        color: !_customByInterval
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: !_customByInterval
                            ? AppColors.success
                            : AppColors.border,
                      ),
                      onSelected: (_) => setState(() => _customByInterval = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Every N Days'),
                      selected: _customByInterval,
                      selectedColor: AppColors.successSoft,
                      backgroundColor: AppColors.bgCard,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        color: _customByInterval
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: _customByInterval
                            ? AppColors.success
                            : AppColors.border,
                      ),
                      onSelected: (_) => setState(() => _customByInterval = true),
                    ),
                  ],
                ),
              ],

              if (_frequency == RepeatFrequency.weekly ||
                  (_frequency == RepeatFrequency.custom && !_customByInterval)) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    final active = _weekdays.contains(day);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (active) {
                            _weekdays.remove(day);
                          } else {
                            _weekdays.add(day);
                            _weekdays.sort();
                          }
                        });
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? AppColors.primarySoft : AppColors.bgCard,
                          border: Border.all(
                            color: active ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            dayLabels[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],

              if (_frequency == RepeatFrequency.custom && _customByInterval) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _everyNDaysCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Repeat every N days',
                    hintText: 'e.g. 2 for alternate days',
                  ),
                ),
              ],

              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: _showMore
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 2,
                            style: const TextStyle(color: AppColors.textPrimary),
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
                                  style: const TextStyle(color: AppColors.textPrimary),
                                  decoration: const InputDecoration(
                                    labelText: 'XP Reward',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _tagsCtrl,
                                  style: const TextStyle(color: AppColors.textPrimary),
                                  decoration: const InputDecoration(
                                    labelText: 'Tags (optional)',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _hasPenalty,
                            onChanged: (v) => setState(() => _hasPenalty = v),
                            title: const Text(
                              'Enable penalty if missed',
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
                              style: const TextStyle(color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Penalty task (optional)',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _penaltyXpCtrl,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'XP deducted if missed (optional)',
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
                  child: Text(_isEditing ? 'Save Changes' : 'Add Habit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
