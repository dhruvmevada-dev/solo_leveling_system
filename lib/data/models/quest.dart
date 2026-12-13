import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

enum QuestRarity { legendary, epic, rare, common }

extension QuestRarityX on QuestRarity {
  Color get color {
    switch (this) {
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

  String get label {
    switch (this) {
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
}

enum QuestStatus { active, completed, failed, locked, penalty }

class Quest {
  final String id;
  String title;
  String description;
  int xpReward;
  DateTime? deadline;
  QuestRarity rarity;
  QuestStatus status;
  List<String> tags;
  String? penaltyTaskId;
  bool hasPenalty;
  int? penaltyXp;
  String? penaltyDescription;
  DateTime? completedAt;
  DateTime createdAt;
  int? unlockLevel;

  /// For penalty quests: 0=first spawn, 1=first escalation, 2=second, 3=final
  int penaltyTier;

  /// XP deducted from hunter when this penalty quest expires unfinished
  int xpPenaltyOnExpiry;

  Quest({
    String? id,
    required this.title,
    this.description = '',
    this.xpReward = 100,
    this.deadline,
    this.rarity = QuestRarity.common,
    this.status = QuestStatus.active,
    this.tags = const [],
    this.penaltyTaskId,
    this.hasPenalty = false,
    this.penaltyXp,
    this.penaltyDescription,
    this.completedAt,
    DateTime? createdAt,
    this.unlockLevel,
    this.penaltyTier = 0,
    this.xpPenaltyOnExpiry = 0,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  bool get hasDeadline => deadline != null;
  bool get isOverdue =>
      deadline != null &&
      deadline!.isBefore(DateTime.now()) &&
      status == QuestStatus.active;
  bool get isLocked => unlockLevel != null;
  bool get isPenalty => status == QuestStatus.penalty;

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

  Color get statusColor {
    switch (status) {
      case QuestStatus.active:
        return AppColors.primary;
      case QuestStatus.completed:
        return AppColors.success;
      case QuestStatus.failed:
        return AppColors.danger;
      case QuestStatus.locked:
        return AppColors.textMuted;
      case QuestStatus.penalty:
        return AppColors.danger;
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
    buf.writeln('QUEST: $title');
    buf.writeln('Status: ${status.name.toUpperCase()}');
    buf.writeln('Rarity: $rarityLabel');
    buf.writeln('XP Reward: +$xpReward XP');
    if (deadline != null) {
      buf.writeln('Deadline: ${AppFormatters.dateTime(deadline!)}');
    }
    if (tags.isNotEmpty) {
      buf.writeln('Tags: ${tags.join(', ')}');
    }
    if (description.trim().isNotEmpty) {
      buf.writeln('\nDescription:\n$description');
    }
    if (hasPenalty) {
      buf.writeln('\nPenalty:');
      if (penaltyDescription != null && penaltyDescription!.isNotEmpty) {
        buf.writeln('- Task: $penaltyDescription');
      }
      if (penaltyXp != null && penaltyXp! > 0) {
        buf.writeln('- XP Loss: -$penaltyXp XP');
      }
    }
    buf.writeln('\nCreated: ${AppFormatters.dateTime(createdAt)}');
    if (completedAt != null) {
      buf.writeln('Completed: ${AppFormatters.dateTime(completedAt!)}');
    }
    return buf.toString().trim();
  }

  Quest copyWith({
    String? title,
    String? description,
    int? xpReward,
    Object? deadline = _sentinel,
    QuestRarity? rarity,
    QuestStatus? status,
    List<String>? tags,
    Object? penaltyTaskId = _sentinel,
    bool? hasPenalty,
    Object? penaltyXp = _sentinel,
    Object? penaltyDescription = _sentinel,
    Object? completedAt = _sentinel,
    Object? unlockLevel = _sentinel,
    int? penaltyTier,
    int? xpPenaltyOnExpiry,
  }) {
    return Quest(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      xpReward: xpReward ?? this.xpReward,
      deadline: deadline == _sentinel ? this.deadline : deadline as DateTime?,
      rarity: rarity ?? this.rarity,
      status: status ?? this.status,
      tags: tags ?? this.tags,
      penaltyTaskId: penaltyTaskId == _sentinel
          ? this.penaltyTaskId
          : penaltyTaskId as String?,
      hasPenalty: hasPenalty ?? this.hasPenalty,
      penaltyXp: penaltyXp == _sentinel ? this.penaltyXp : penaltyXp as int?,
      penaltyDescription: penaltyDescription == _sentinel
          ? this.penaltyDescription
          : penaltyDescription as String?,
      completedAt: completedAt == _sentinel
          ? this.completedAt
          : completedAt as DateTime?,
      createdAt: createdAt,
      unlockLevel:
          unlockLevel == _sentinel ? this.unlockLevel : unlockLevel as int?,
      penaltyTier: penaltyTier ?? this.penaltyTier,
      xpPenaltyOnExpiry: xpPenaltyOnExpiry ?? this.xpPenaltyOnExpiry,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'xpReward': xpReward,
        'deadline': deadline?.toIso8601String(),
        'rarity': rarity.index,
        'status': status.index,
        'tags': tags,
        'penaltyTaskId': penaltyTaskId,
        'hasPenalty': hasPenalty,
        'penaltyXp': penaltyXp,
        'penaltyDescription': penaltyDescription,
        'completedAt': completedAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'unlockLevel': unlockLevel,
        'penaltyTier': penaltyTier,
        'xpPenaltyOnExpiry': xpPenaltyOnExpiry,
      };

  factory Quest.fromJson(Map<String, dynamic> json) {
    final rarityIdx = ((json['rarity'] as num?)?.toInt() ?? 3)
        .clamp(0, QuestRarity.values.length - 1);
    final statusIdx = ((json['status'] as num?)?.toInt() ?? 0)
        .clamp(0, QuestStatus.values.length - 1);

    return Quest(
      id: json['id'],
      title: json['title'] ?? 'Untitled Quest',
      description: json['description'] ?? '',
      xpReward: (json['xpReward'] as num?)?.toInt() ?? 100,
      deadline:
          json['deadline'] != null ? DateTime.tryParse(json['deadline']) : null,
      rarity: QuestRarity.values[rarityIdx],
      status: QuestStatus.values[statusIdx],
      tags: List<String>.from(json['tags'] ?? []),
      penaltyTaskId: json['penaltyTaskId'],
      hasPenalty: json['hasPenalty'] ?? false,
      penaltyXp: (json['penaltyXp'] as num?)?.toInt(),
      penaltyDescription: json['penaltyDescription'],
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'])
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      unlockLevel: (json['unlockLevel'] as num?)?.toInt(),
      penaltyTier: (json['penaltyTier'] as num?)?.toInt() ?? 0,
      xpPenaltyOnExpiry: (json['xpPenaltyOnExpiry'] as num?)?.toInt() ?? 0,
    );
  }
}

const Object _sentinel = Object();
