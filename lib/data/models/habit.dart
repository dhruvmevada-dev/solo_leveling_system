import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import 'quest.dart';

enum RepeatFrequency { daily, weekly, monthly, custom }

enum HabitStatus { active, completedToday, archived }

class RepeatConfig {
  final RepeatFrequency frequency;
  final List<int> weekdays;
  final int? everyNDays;
  final TimeOfDay resetTime;
  final DateTime? endDate;

  const RepeatConfig({
    this.frequency = RepeatFrequency.daily,
    this.weekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.everyNDays,
    this.resetTime = const TimeOfDay(hour: 0, minute: 0),
    this.endDate,
  });

  bool get isForever => endDate == null;

  bool isDueOn(DateTime date, {DateTime? createdAt, DateTime? lastCompleted}) {
    if (endDate != null) {
      final endDay = DateTime(endDate!.year, endDate!.month, endDate!.day);
      final targetDay = DateTime(date.year, date.month, date.day);
      if (targetDay.isAfter(endDay)) return false;
    }

    switch (frequency) {
      case RepeatFrequency.daily:
        return true;
      case RepeatFrequency.weekly:
        return weekdays.contains(date.weekday);
      case RepeatFrequency.monthly:
        if (lastCompleted == null) return true;
        return lastCompleted.year != date.year ||
            lastCompleted.month != date.month;
      case RepeatFrequency.custom:
        if (everyNDays != null && everyNDays! > 1) {
          final anchor = lastCompleted ?? createdAt;
          if (anchor == null) return true;
          final anchorDay = DateTime(anchor.year, anchor.month, anchor.day);
          final targetDay = DateTime(date.year, date.month, date.day);
          return targetDay.difference(anchorDay).inDays >= everyNDays!;
        }
        return weekdays.contains(date.weekday);
    }
  }

  bool isDueToday(DateTime now) => isDueOn(now);

  String get frequencyLabel {
    switch (frequency) {
      case RepeatFrequency.daily:
        return 'Every day';
      case RepeatFrequency.weekly:
        if (weekdays.length == 7) return 'Every day';
        if (weekdays.length == 5 &&
            !weekdays.contains(6) &&
            !weekdays.contains(7)) {
          return 'Weekdays';
        }
        const names = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return weekdays.map((d) => names[d]).join(', ');
      case RepeatFrequency.monthly:
        return 'Every month';
      case RepeatFrequency.custom:
        if (everyNDays != null && everyNDays! > 1) {
          return 'Every $everyNDays days';
        }
        const names = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        if (weekdays.length == 7) return 'Every day';
        if (weekdays.isEmpty) return 'Custom';
        return weekdays.map((d) => names[d]).join(', ');
    }
  }

  Map<String, dynamic> toJson() => {
        'frequency': frequency.index,
        'weekdays': weekdays,
        'everyNDays': everyNDays,
        'resetTimeHour': resetTime.hour,
        'resetTimeMinute': resetTime.minute,
        'endDate': endDate?.toIso8601String(),
      };

  factory RepeatConfig.fromJson(Map<String, dynamic> j) {
    final freqIdx = ((j['frequency'] as num?)?.toInt() ?? 0)
        .clamp(0, RepeatFrequency.values.length - 1);
    return RepeatConfig(
      frequency: RepeatFrequency.values[freqIdx],
      weekdays: List<int>.from(j['weekdays'] ?? [1, 2, 3, 4, 5, 6, 7]),
      everyNDays: (j['everyNDays'] as num?)?.toInt(),
      resetTime: TimeOfDay(
        hour: (j['resetTimeHour'] as num?)?.toInt() ?? 0,
        minute: (j['resetTimeMinute'] as num?)?.toInt() ?? 0,
      ),
      endDate: j['endDate'] != null ? DateTime.tryParse(j['endDate']) : null,
    );
  }
}

class Habit {
  final String id;
  String title;
  String description;
  int xpReward;
  QuestRarity rarity;
  List<String> tags;
  RepeatConfig repeatConfig;
  HabitStatus status;
  int currentStreak;
  int longestStreak;
  int totalCompletions;
  DateTime? lastCompletedDate;
  DateTime createdAt;
  List<DateTime> completionHistory;

  // Penalty fields
  bool hasPenalty;
  String? penaltyDescription;
  int? penaltyXpDeduction;
  int totalMissedDays;

  /// Prevents spawning duplicate penalty quests on the same day!
  DateTime? lastPenaltyDate;

  Habit({
    String? id,
    required this.title,
    this.description = '',
    this.xpReward = 50,
    this.rarity = QuestRarity.common,
    this.tags = const [],
    RepeatConfig? repeatConfig,
    this.status = HabitStatus.active,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalCompletions = 0,
    this.lastCompletedDate,
    DateTime? createdAt,
    List<DateTime>? completionHistory,
    this.hasPenalty = false,
    this.penaltyDescription,
    this.penaltyXpDeduction,
    this.totalMissedDays = 0,
    this.lastPenaltyDate,
  })  : id = id ?? const Uuid().v4(),
        repeatConfig = repeatConfig ?? const RepeatConfig(),
        createdAt = createdAt ?? DateTime.now(),
        completionHistory = completionHistory ?? [];

  bool get isCompletedToday {
    if (lastCompletedDate == null) return false;
    final now = DateTime.now();
    return lastCompletedDate!.year == now.year &&
        lastCompletedDate!.month == now.month &&
        lastCompletedDate!.day == now.day;
  }

  bool get isDueToday => repeatConfig.isDueOn(
        DateTime.now(),
        createdAt: createdAt,
        lastCompleted: lastCompletedDate,
      );

  bool get isExpired =>
      repeatConfig.endDate != null &&
      DateTime.now().isAfter(repeatConfig.endDate!);

  bool wasPenalizedForDay(DateTime day) {
    if (lastPenaltyDate == null) return false;
    return lastPenaltyDate!.year == day.year &&
        lastPenaltyDate!.month == day.month &&
        lastPenaltyDate!.day == day.day;
  }

  Color get rarityColor {
    switch (rarity) {
      case QuestRarity.legendary:
        return AppColors.rarityLegendary;
      case QuestRarity.epic:
        return AppColors.rarityEpic;
      case QuestRarity.rare:
        return AppColors.rarityRare;
      case QuestRarity.common:
        return AppColors.rarityCommon;
    }
  }

  String get rarityLabel {
    switch (rarity) {
      case QuestRarity.legendary:
        return 'LEGENDARY';
      case QuestRarity.epic:
        return 'EPIC';
      case QuestRarity.rare:
        return 'RARE';
      case QuestRarity.common:
        return 'COMMON';
    }
  }

  String toTxt() {
    final buf = StringBuffer();
    buf.writeln('HABIT: $title');
    buf.writeln('Frequency: ${repeatConfig.frequencyLabel}');
    buf.writeln('XP Reward: +$xpReward XP');
    buf.writeln(
        'Current Streak: $currentStreak days (Best: $longestStreak days)');
    buf.writeln('Total Completions: $totalCompletions');
    if (tags.isNotEmpty) {
      buf.writeln('Tags: ${tags.join(', ')}');
    }
    if (description.trim().isNotEmpty) {
      buf.writeln('\nDescription:\n$description');
    }
    if (hasPenalty) {
      buf.writeln('\nPenalty if Missed:');
      if (penaltyDescription != null && penaltyDescription!.isNotEmpty) {
        buf.writeln('- Task: $penaltyDescription');
      }
      if (penaltyXpDeduction != null && penaltyXpDeduction! > 0) {
        buf.writeln('- XP Loss: -$penaltyXpDeduction XP');
      }
    }
    buf.writeln('\nCreated: ${AppFormatters.dateTime(createdAt)}');
    return buf.toString().trim();
  }

  Habit copyWith({
    String? title,
    String? description,
    int? xpReward,
    QuestRarity? rarity,
    List<String>? tags,
    RepeatConfig? repeatConfig,
    HabitStatus? status,
    int? currentStreak,
    int? longestStreak,
    int? totalCompletions,
    Object? lastCompletedDate = _sentinel,
    List<DateTime>? completionHistory,
    bool? hasPenalty,
    Object? penaltyDescription = _sentinel,
    Object? penaltyXpDeduction = _sentinel,
    int? totalMissedDays,
    Object? lastPenaltyDate = _sentinel,
  }) =>
      Habit(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        xpReward: xpReward ?? this.xpReward,
        rarity: rarity ?? this.rarity,
        tags: tags ?? this.tags,
        repeatConfig: repeatConfig ?? this.repeatConfig,
        status: status ?? this.status,
        currentStreak: currentStreak ?? this.currentStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        totalCompletions: totalCompletions ?? this.totalCompletions,
        lastCompletedDate: lastCompletedDate == _sentinel
            ? this.lastCompletedDate
            : lastCompletedDate as DateTime?,
        createdAt: createdAt,
        completionHistory: completionHistory ?? this.completionHistory,
        hasPenalty: hasPenalty ?? this.hasPenalty,
        penaltyDescription: penaltyDescription == _sentinel
            ? this.penaltyDescription
            : penaltyDescription as String?,
        penaltyXpDeduction: penaltyXpDeduction == _sentinel
            ? this.penaltyXpDeduction
            : penaltyXpDeduction as int?,
        totalMissedDays: totalMissedDays ?? this.totalMissedDays,
        lastPenaltyDate: lastPenaltyDate == _sentinel
            ? this.lastPenaltyDate
            : lastPenaltyDate as DateTime?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'xpReward': xpReward,
        'rarity': rarity.index,
        'tags': tags,
        'repeatConfig': repeatConfig.toJson(),
        'status': status.index,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'totalCompletions': totalCompletions,
        'lastCompletedDate': lastCompletedDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'completionHistory':
            completionHistory.map((d) => d.toIso8601String()).toList(),
        'hasPenalty': hasPenalty,
        'penaltyDescription': penaltyDescription,
        'penaltyXpDeduction': penaltyXpDeduction,
        'totalMissedDays': totalMissedDays,
        'lastPenaltyDate': lastPenaltyDate?.toIso8601String(),
      };

  factory Habit.fromJson(Map<String, dynamic> j) {
    final rarityIdx = ((j['rarity'] as num?)?.toInt() ?? 3)
        .clamp(0, QuestRarity.values.length - 1);
    final statusIdx = ((j['status'] as num?)?.toInt() ?? 0)
        .clamp(0, HabitStatus.values.length - 1);

    return Habit(
      id: j['id'],
      title: j['title'] ?? 'Untitled Habit',
      description: j['description'] ?? '',
      xpReward: (j['xpReward'] as num?)?.toInt() ?? 50,
      rarity: QuestRarity.values[rarityIdx],
      tags: List<String>.from(j['tags'] ?? []),
      repeatConfig: j['repeatConfig'] != null
          ? RepeatConfig.fromJson(Map<String, dynamic>.from(j['repeatConfig']))
          : const RepeatConfig(),
      status: HabitStatus.values[statusIdx],
      currentStreak: (j['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (j['longestStreak'] as num?)?.toInt() ?? 0,
      totalCompletions: (j['totalCompletions'] as num?)?.toInt() ?? 0,
      lastCompletedDate: j['lastCompletedDate'] != null
          ? DateTime.tryParse(j['lastCompletedDate'])
          : null,
      createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
      completionHistory: (j['completionHistory'] as List<dynamic>? ?? [])
          .map((d) => DateTime.tryParse(d.toString()))
          .whereType<DateTime>()
          .toList(),
      hasPenalty: j['hasPenalty'] ?? false,
      penaltyDescription: j['penaltyDescription'],
      penaltyXpDeduction: (j['penaltyXpDeduction'] as num?)?.toInt(),
      totalMissedDays: (j['totalMissedDays'] as num?)?.toInt() ?? 0,
      lastPenaltyDate: j['lastPenaltyDate'] != null
          ? DateTime.tryParse(j['lastPenaltyDate'])
          : null,
    );
  }
}

const Object _sentinel = Object();
