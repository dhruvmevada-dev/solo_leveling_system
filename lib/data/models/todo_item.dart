import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/formatters.dart';
import 'quest.dart';

class TodoItem {
  final String id;
  String title;
  String notes;
  bool isDone;
  QuestRarity rarity;
  DateTime? dueDate;
  int xpReward;
  DateTime createdAt;
  DateTime? completedAt;

  TodoItem({
    String? id,
    required this.title,
    this.notes = '',
    this.isDone = false,
    this.rarity = QuestRarity.common,
    this.dueDate,
    this.xpReward = 20,
    DateTime? createdAt,
    this.completedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Color get rarityColor => rarity.color;
  String get rarityLabel => rarity.label;

  String toTxt() {
    final buf = StringBuffer();
    buf.writeln('TODO: [${isDone ? 'x' : ' '}] $title');
    buf.writeln('Rarity: $rarityLabel');
    if (xpReward > 0) buf.writeln('XP Reward: +$xpReward XP');
    if (dueDate != null) buf.writeln('Due: ${AppFormatters.dateTime(dueDate!)}');
    if (notes.trim().isNotEmpty) buf.writeln('\nNotes:\n$notes');
    buf.writeln('\nCreated: ${AppFormatters.dateTime(createdAt)}');
    if (completedAt != null) {
      buf.writeln('Completed: ${AppFormatters.dateTime(completedAt!)}');
    }
    return buf.toString().trim();
  }

  TodoItem copyWith({
    String? title,
    String? notes,
    bool? isDone,
    QuestRarity? rarity,
    Object? dueDate = _sentinel,
    int? xpReward,
    Object? completedAt = _sentinel,
  }) =>
      TodoItem(
        id: id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        isDone: isDone ?? this.isDone,
        rarity: rarity ?? this.rarity,
        dueDate: dueDate == _sentinel ? this.dueDate : dueDate as DateTime?,
        xpReward: xpReward ?? this.xpReward,
        createdAt: createdAt,
        completedAt:
            completedAt == _sentinel ? this.completedAt : completedAt as DateTime?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'isDone': isDone,
        'rarity': rarity.index,
        'dueDate': dueDate?.toIso8601String(),
        'xpReward': xpReward,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TodoItem.fromJson(Map<String, dynamic> j) {
    QuestRarity parsedRarity = QuestRarity.common;
    if (j['rarity'] != null) {
      final idx = (j['rarity'] as num).toInt().clamp(0, QuestRarity.values.length - 1);
      parsedRarity = QuestRarity.values[idx];
    } else if (j['priority'] != null) {
      // Backward compatibility for existing CSV rows saved with priority (0=low,1=normal,2=high)
      final p = (j['priority'] as num).toInt();
      parsedRarity = switch (p) {
        2 => QuestRarity.epic,
        1 => QuestRarity.rare,
        _ => QuestRarity.common,
      };
    }

    return TodoItem(
      id: j['id'],
      title: j['title'] ?? 'Untitled Todo',
      notes: j['notes'] ?? '',
      isDone: j['isDone'] ?? false,
      rarity: parsedRarity,
      dueDate: j['dueDate'] != null ? DateTime.tryParse(j['dueDate']) : null,
      xpReward: (j['xpReward'] as num?)?.toInt() ?? 20,
      createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
      completedAt:
          j['completedAt'] != null ? DateTime.tryParse(j['completedAt']) : null,
    );
  }
}

const Object _sentinel = Object();
