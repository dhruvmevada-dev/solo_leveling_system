import 'package:flutter/foundation.dart';
import '../data/models/quest.dart';
import '../data/models/hunter.dart';
import '../data/services/csv_storage_service.dart';

class QuestProvider extends ChangeNotifier {
  final CsvStorageService _storage = CsvStorageService();

  List<Quest> _quests = [];
  Hunter _hunter = Hunter(name: 'Hunter');
  bool _isLoading = true;

  List<Quest> get quests => List.unmodifiable(_quests);
  Hunter get hunter => _hunter;
  bool get isLoading => _isLoading;
  MigrationSummary get migrationSummary => _storage.migrationSummary;

  List<Quest> get activeQuests => _quests
      .where((q) =>
          q.status == QuestStatus.active &&
          (q.unlockLevel == null || q.unlockLevel! <= _hunter.level))
      .toList()
    ..sort((a, b) {
      if (a.deadline == null && b.deadline == null) return 0;
      if (a.deadline == null) return 1;
      if (b.deadline == null) return -1;
      return a.deadline!.compareTo(b.deadline!);
    });

  List<Quest> get penaltyQuests =>
      _quests.where((q) => q.status == QuestStatus.penalty).toList()
        ..sort((a, b) {
          if (a.deadline == null && b.deadline == null) return 0;
          if (a.deadline == null) return 1;
          if (b.deadline == null) return -1;
          return a.deadline!.compareTo(b.deadline!);
        });

  List<Quest> get completedQuests =>
      _quests.where((q) => q.status == QuestStatus.completed).toList()
        ..sort((a, b) =>
            (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt));

  List<Quest> get failedQuests =>
      _quests.where((q) => q.status == QuestStatus.failed).toList();

  List<Quest> get lockedQuests => _quests
      .where((q) => q.unlockLevel != null && q.unlockLevel! > _hunter.level)
      .toList();

  List<Quest> get noDeadlineQuests => _quests
      .where((q) =>
          q.deadline == null &&
          q.status == QuestStatus.active &&
          (q.unlockLevel == null || q.unlockLevel! <= _hunter.level))
      .toList();

  Future<PenaltyEscalationResult> init() async {
    _isLoading = true;
    notifyListeners();

    await _storage.init();
    _hunter = await _storage.loadHunter() ?? Hunter(name: 'Hunter');
    _quests = await _storage.loadQuests();

    if (_quests.isEmpty) {
      _quests = _defaultQuests();
      await _persist();
    }

    final result = await _checkOverdueQuests();
    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> reloadFromStorage() async {
    _hunter = await _storage.loadHunter() ?? Hunter(name: 'Hunter');
    _quests = await _storage.loadQuests();
    notifyListeners();
  }

  Future<PenaltyEscalationResult> _checkOverdueQuests() async {
    bool changed = false;
    int totalXpLost = 0;
    int escalatedCount = 0;
    final now = DateTime.now();

    // Snapshot length so newly appended penalty quests aren't processed twice in same loop
    final initialLength = _quests.length;
    for (int i = 0; i < initialLength; i++) {
      final q = _quests[i];
      if (q.deadline == null || !q.deadline!.isBefore(now)) continue;

      if (q.status == QuestStatus.active) {
        _quests[i] = q.copyWith(status: QuestStatus.failed);
        if (q.hasPenalty) {
          _hunter.totalPenaltiesFaced++;
          if (q.penaltyXp != null && q.penaltyXp! > 0) {
            _hunter.deductXp(q.penaltyXp!);
            totalXpLost += q.penaltyXp!;
          }
          _spawnPenaltyQuest(q);
          escalatedCount++;
        }
        changed = true;
      } else if (q.status == QuestStatus.penalty) {
        final xpLoss = q.xpPenaltyOnExpiry;
        if (xpLoss > 0) {
          _hunter.deductXp(xpLoss);
          totalXpLost += xpLoss;
        }
        _quests[i] = q.copyWith(status: QuestStatus.failed);

        if (q.penaltyTier < 3) {
          _spawnEscalatedPenalty(q);
          _hunter.totalPenaltiesFaced++;
          escalatedCount++;
        }
        changed = true;
      }
    }

    if (changed) {
      await _persist();
    }

    return PenaltyEscalationResult(
      hadEscalations: escalatedCount > 0 || totalXpLost > 0,
      escalatedCount: escalatedCount,
      totalXpLost: totalXpLost,
    );
  }

  void _spawnEscalatedPenalty(Quest failedPenalty) {
    final tier = failedPenalty.penaltyTier + 1;
    final (hours, xpLoss, label) = switch (tier) {
      1 => (12, failedPenalty.xpPenaltyOnExpiry + 50, 'ESCALATED'),
      2 => (6, failedPenalty.xpPenaltyOnExpiry + 100, 'SEVERE'),
      _ => (3, failedPenalty.xpPenaltyOnExpiry + 200, 'FINAL'),
    };

    String coreTitle = failedPenalty.title
        .replaceFirst(
          RegExp(r'^.*?(PENALTY:|ESCALATED:|SEVERE:|SEVERE PENALTY:|FINAL:|FINAL WARNING:)\s*'),
          '',
        )
        .trim();
    if (coreTitle.isEmpty) coreTitle = 'Complete missed penalty';

    final escalated = Quest(
      title: '$label: $coreTitle',
      description:
          'You ignored a penalty quest. Tier $tier punishment — ${hours}h remaining '
          'before -$xpLoss XP is deducted.',
      xpReward: (failedPenalty.xpReward * 0.5).ceil().clamp(10, 5000),
      deadline: DateTime.now().add(Duration(hours: hours)),
      rarity: tier >= 3 ? QuestRarity.epic : QuestRarity.rare,
      status: QuestStatus.penalty,
      tags: ['PENALTY', 'TIER $tier'],
      hasPenalty: false,
      penaltyTier: tier,
      xpPenaltyOnExpiry: xpLoss,
    );

    _quests.add(escalated);
  }

  Future<void> addQuest(Quest quest) async {
    _quests.add(quest);
    await _persist();
    notifyListeners();
  }

  Future<void> updateQuest(Quest updated) async {
    final idx = _quests.indexWhere((q) => q.id == updated.id);
    if (idx != -1) {
      _quests[idx] = updated;
      await _persist();
      notifyListeners();
    }
  }

  Future<void> deleteQuest(String id) async {
    _quests.removeWhere((q) => q.id == id);
    await _persist();
    notifyListeners();
  }

  Future<LevelUpResult> completeQuest(String id) async {
    final idx = _quests.indexWhere((q) => q.id == id);
    if (idx == -1) return LevelUpResult(didLevelUp: false, newLevel: _hunter.level);

    final quest = _quests[idx];
    if (quest.status == QuestStatus.completed) {
      return LevelUpResult(didLevelUp: false, newLevel: _hunter.level);
    }

    _quests[idx] = quest.copyWith(
      status: QuestStatus.completed,
      completedAt: DateTime.now(),
    );

    if (quest.status == QuestStatus.penalty) {
      _hunter.totalPenaltiesCompleted++;
    } else {
      _hunter.totalQuestsCompleted++;
    }

    final result = await awardExternalXp(quest.xpReward, shouldNotify: false);
    await _persist();
    notifyListeners();
    return result;
  }

  Future<void> failQuest(String id) async {
    final idx = _quests.indexWhere((q) => q.id == id);
    if (idx == -1) return;

    final quest = _quests[idx];
    _quests[idx] = quest.copyWith(status: QuestStatus.failed);
    _hunter.totalPenaltiesFaced++;

    if (quest.hasPenalty) {
      _spawnPenaltyQuest(quest);
      if (quest.penaltyXp != null && quest.penaltyXp! > 0) {
        _hunter.deductXp(quest.penaltyXp!);
      }
    }

    await _persist();
    notifyListeners();
  }

  void _spawnPenaltyQuest(Quest failedQuest) {
    final hasTask = failedQuest.penaltyDescription != null &&
        failedQuest.penaltyDescription!.trim().isNotEmpty;
    if (!hasTask) return;

    final baseXpLoss = ((failedQuest.penaltyXp ?? 0) + 25).clamp(25, 500);
    final penaltyQuest = Quest(
      title: 'PENALTY: ${failedQuest.penaltyDescription!.trim()}',
      description:
          'You failed "${failedQuest.title}". Complete this within 24 hours '
          'to avoid escalation and -$baseXpLoss XP.',
      xpReward: (failedQuest.xpReward * 0.25).ceil().clamp(10, 1000),
      deadline: DateTime.now().add(const Duration(hours: 24)),
      rarity: QuestRarity.common,
      status: QuestStatus.penalty,
      tags: ['PENALTY', 'QUEST'],
      hasPenalty: false,
      penaltyTier: 0,
      xpPenaltyOnExpiry: baseXpLoss,
    );
    _quests.add(penaltyQuest);
  }

  /// Centralized XP award path used by Quests, Habits, and Todos.
  Future<LevelUpResult> awardExternalXp(
    int xp, {
    bool shouldNotify = true,
  }) async {
    if (xp <= 0) {
      return LevelUpResult(didLevelUp: false, newLevel: _hunter.level);
    }

    _hunter.addXp(xp);
    bool didLevelUp = false;
    int newLevel = _hunter.level;

    while (_hunter.canLevelUp()) {
      _hunter.levelUp();
      didLevelUp = true;
      newLevel = _hunter.level;
    }

    _checkAndGrantAchievements();
    await _storage.saveHunter(_hunter);
    if (shouldNotify) notifyListeners();

    return LevelUpResult(didLevelUp: didLevelUp, newLevel: newLevel);
  }

  Future<void> updateHunterName(String name) async {
    _hunter.name = name;
    await _storage.saveHunter(_hunter);
    notifyListeners();
  }

  Future<void> updateHunterTitle(String? title) async {
    _hunter.title = title;
    await _storage.saveHunter(_hunter);
    notifyListeners();
  }

  Future<void> updateProfileImage(String? path) async {
    _hunter.profileImagePath = path;
    await _storage.saveHunter(_hunter);
    notifyListeners();
  }

  void _checkAndGrantAchievements() {
    final existingIds = _hunter.achievements.map((a) => a.id).toSet();
    final checks = [
      _AchievementCheck('first_quest', 'First Blood', 'Complete your first quest', '⚔',
          _hunter.totalQuestsCompleted >= 1, 50),
      _AchievementCheck('ten_quests', 'Seasoned Hunter', 'Complete 10 quests', '🗡',
          _hunter.totalQuestsCompleted >= 10, 200),
      _AchievementCheck('fifty_quests', 'Veteran Hunter', 'Complete 50 quests', '💀',
          _hunter.totalQuestsCompleted >= 50, 500),
      _AchievementCheck('level_10', 'Awakened', 'Reach Level 10', '✨',
          _hunter.level >= 10, 300),
      _AchievementCheck('level_25', 'C-Rank Promoted', 'Reach Level 25', '🔵',
          _hunter.level >= 25, 500),
      _AchievementCheck('level_50', 'B-Rank Elite', 'Reach Level 50', '🏆',
          _hunter.level >= 50, 1000),
      _AchievementCheck('streak_7', '7-Day Streak', 'Maintain a 7-day streak', '🔥',
          _hunter.streakDays >= 7, 350),
      _AchievementCheck('penalty_survivor', 'Penalty Survivor', 'Complete a penalty quest', '🛡',
          _hunter.totalPenaltiesCompleted >= 1, 150),
    ];

    for (final check in checks) {
      if (check.condition && !existingIds.contains(check.id)) {
        _hunter.achievements.add(Achievement(
          id: check.id,
          title: check.title,
          description: check.desc,
          icon: check.icon,
          unlockedAt: DateTime.now(),
          xpBonus: check.xpBonus,
        ));
        _hunter.addXp(check.xpBonus);
      }
    }
  }

  Future<void> _persist() async {
    await _storage.saveHunter(_hunter);
    await _storage.saveQuests(_quests);
  }

  Future<void> persistHunter() async {
    await _storage.saveHunter(_hunter);
    notifyListeners();
  }

  List<Quest> _defaultQuests() {
    final now = DateTime.now();
    return [
      Quest(
        title: 'Deep Work Session',
        description: 'Complete 2 hours of focused work without distractions.',
        xpReward: 250,
        deadline: DateTime(now.year, now.month, now.day, 23, 59),
        rarity: QuestRarity.rare,
        tags: ['FOCUS'],
        hasPenalty: true,
        penaltyXp: 50,
        penaltyDescription: '30m extra focus review',
      ),
      Quest(
        title: 'Build Something Useful',
        description: 'Open-ended personal project quest — complete at your own pace.',
        xpReward: 500,
        deadline: null,
        rarity: QuestRarity.epic,
        tags: ['PROJECT'],
      ),
    ];
  }
}

class LevelUpResult {
  final bool didLevelUp;
  final int newLevel;
  const LevelUpResult({required this.didLevelUp, required this.newLevel});
}

class PenaltyEscalationResult {
  final bool hadEscalations;
  final int escalatedCount;
  final int totalXpLost;
  const PenaltyEscalationResult({
    required this.hadEscalations,
    required this.escalatedCount,
    required this.totalXpLost,
  });
}

class _AchievementCheck {
  final String id, title, desc, icon;
  final bool condition;
  final int xpBonus;
  const _AchievementCheck(
    this.id,
    this.title,
    this.desc,
    this.icon,
    this.condition,
    this.xpBonus,
  );
}
