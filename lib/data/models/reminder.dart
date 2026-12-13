import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

enum ReminderCategory { general, health, productivity, personal, learning, other }

extension ReminderCategoryX on ReminderCategory {
  String get label {
    switch (this) {
      case ReminderCategory.general:
        return 'General';
      case ReminderCategory.health:
        return 'Health';
      case ReminderCategory.productivity:
        return 'Productivity';
      case ReminderCategory.personal:
        return 'Personal';
      case ReminderCategory.learning:
        return 'Learning';
      case ReminderCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case ReminderCategory.general:
        return Icons.push_pin_outlined;
      case ReminderCategory.health:
        return Icons.favorite_outline;
      case ReminderCategory.productivity:
        return Icons.bolt_outlined;
      case ReminderCategory.personal:
        return Icons.person_outline;
      case ReminderCategory.learning:
        return Icons.menu_book_outlined;
      case ReminderCategory.other:
        return Icons.more_horiz;
    }
  }
}

class Reminder {
  final String id;
  String title;
  String note;
  ReminderCategory category;
  List<String> tags;
  String emoji;
  bool isPinned;
  Color color;
  DateTime createdAt;
  DateTime updatedAt;

  Reminder({
    String? id,
    required this.title,
    this.note = '',
    this.category = ReminderCategory.general,
    this.tags = const [],
    this.emoji = '📌',
    this.isPinned = false,
    Color? color,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        color = color ?? AppColors.primary,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get categoryLabel => category.label;
  IconData get categoryIcon => category.icon;

  String toTxt() {
    final buf = StringBuffer();
    buf.writeln('REMINDER: $emoji $title');
    buf.writeln('Category: $categoryLabel');
    if (tags.isNotEmpty) buf.writeln('Tags: ${tags.join(', ')}');
    if (isPinned) buf.writeln('Pinned: Yes');
    if (note.trim().isNotEmpty) {
      buf.writeln('\nDetails:\n$note');
    }
    buf.writeln('\nUpdated: ${AppFormatters.dateTime(updatedAt)}');
    return buf.toString().trim();
  }

  Reminder copyWith({
    String? title,
    String? note,
    ReminderCategory? category,
    List<String>? tags,
    String? emoji,
    bool? isPinned,
    Color? color,
  }) =>
      Reminder(
        id: id,
        title: title ?? this.title,
        note: note ?? this.note,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        emoji: emoji ?? this.emoji,
        isPinned: isPinned ?? this.isPinned,
        color: color ?? this.color,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'category': category.index,
        'tags': tags,
        'emoji': emoji,
        'isPinned': isPinned,
        'color': color.toARGB32(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Reminder.fromJson(Map<String, dynamic> j) {
    final catIdx = ((j['category'] as num?)?.toInt() ?? 0)
        .clamp(0, ReminderCategory.values.length - 1);
    return Reminder(
      id: j['id'],
      title: j['title'] ?? 'Untitled Reminder',
      note: j['note'] ?? '',
      category: ReminderCategory.values[catIdx],
      tags: List<String>.from(j['tags'] ?? []),
      emoji: j['emoji'] ?? '📌',
      isPinned: j['isPinned'] ?? false,
      color: j['color'] != null
          ? Color((j['color'] as num).toInt())
          : AppColors.primary,
      createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(j['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }
}
