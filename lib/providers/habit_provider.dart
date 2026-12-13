import 'package:flutter/foundation.dart';
import '../data/models/habit.dart';
import '../data/models/quest.dart';
import '../data/services/csv_storage_service.dart';
import 'quest_provider.dart';

class HabitProvider extends ChangeNotifier {
  final CsvStorageService _storage = CsvStorageService();
  final QuestProvider _questProvider;

  List<Habit> _habits = [];
  bool _isLoading = true;

  HabitProvider(this._questProvider);

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;

  List<Habit> get activeHabits => _habits
      .where((h) => h.status == HabitStatus.active && !h.isExpired && h.isDueToday)
      .toList();

  List<Habit> get allHabits =>
      _habits.where((h) => h.status == HabitStatus.active).toList();

  List<Habit> get archivedHabits =>
      _habits.where((h) => h.status == HabitStatus.archived || h.isExpired).toList();

  List<Habit> get completedToday =>
      activeHabits.where((h) => h.isCompletedToday).toList();

  List<Habit> get pendingToday =>
      activeHabits.where((h) => !h.isCompletedToday).toList();

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    await _storage.init();
    _habits = await _storage.loadHabits();
    if (_habits.isEmpty) {
      _habits = _defaultHabits();
      await _storage.saveHabits(_habits);
    }

    await _checkMissedDaysAndSpawnPenalties();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadFromStorage() async {
    _habits = await _storage.loadHabits();
    notifyListeners();
  }

  /// Checks if any active penalty habit was missed yesterday.
  /// Tracks `lastPenaltyDate` so reopening the app never spawns duplicate penalties!
  Future<void> _checkMissedDaysAndSpawnPenalties() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    bool changed = false;

    for (int i = 0; i < _habits.length; i++) {
      final h = _habits[i];
      if (h.status != HabitStatus.active || !h.hasPenalty || h.isExpired) continue;

      // Already penalized for yesterday? Skip!
      if (h.wasPenalizedForDay(yesterday)) continue;

      // Was it due yesterday?
      if (!h.repeatConfig.isDueOn(
        yesterday,
        createdAt: h.createdAt,
        lastCompleted: h.lastCompletedDate,
      )) {
        continue;
      }

      final createdDay = DateTime(h.createdAt.year, h.createdAt.month, h.createdAt.day);
      if (!createdDay.isBefore(today)) continue;

      bool missed = false;
      if (h.lastCompletedDate == null) {
        missed = true;
      } else {
        final lastDay = DateTime(
          h.lastCompletedDate!.year,
          h.lastCompletedDate!.month,
          h.lastCompletedDate!.day,
        );
        if (lastDay.isBefore(yesterday)) {
          missed = true;
        }
      }

      if (missed) {
        await _spawnHabitPenalty(h);
        _habits[i] = h.copyWith(
          totalMissedDays: h.totalMissedDays + 1,
          currentStreak: 0,
          lastPenaltyDate: yesterday,
        );
        changed = true;
      }
    }

    if (changed) {
      await _storage.saveHabits(_habits);
      await _questProvider.persistHunter();
    }
  }

  Future<void> _spawnHabitPenalty(Habit habit) async {
    final penaltyDesc = habit.penaltyDescription?.trim().isNotEmpty == true
        ? habit.penaltyDescription!.trim()
        : 'Make up for missed "${habit.title}"';

    final xpDeduction = habit.penaltyXpDeduction ?? 0;
    if (xpDeduction > 0) {
      _questProvider.hunter.deductXp(xpDeduction);
    }
    _questProvider.hunter.totalPenaltiesFaced++;

    final penaltyQuest = Quest(
      title: 'PENALTY: $penaltyDesc',
      description:
          'You missed habit "${habit.title}" yesterday. Complete within 24 hours to avoid escalation.',
      xpReward: (habit.xpReward * 0.25).ceil().clamp(10, 500),
      deadline: DateTime.now().add(const Duration(hours: 24)),
      rarity: QuestRarity.common,
      status: QuestStatus.penalty,
      tags: ['PENALTY', 'HABIT'],
      hasPenalty: false,
      xpPenaltyOnExpiry: (xpDeduction + 25).clamp(25, 300),
    );

    await _questProvider.addQuest(penaltyQuest);
  }

  Future<void> addHabit(Habit habit) async {
    _habits.add(habit);
    await _storage.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> updateHabit(Habit updated) async {
    final idx = _habits.indexWhere((h) => h.id == updated.id);
    if (idx != -1) {
      _habits[idx] = updated;
      await _storage.saveHabits(_habits);
      notifyListeners();
    }
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    await _storage.saveHabits(_habits);
    notifyListeners();
  }

  Future<void> archiveHabit(String id) async {
    final idx = _habits.indexWhere((h) => h.id == id);
    if (idx != -1) {
      _habits[idx] = _habits[idx].copyWith(status: HabitStatus.archived);
      await _storage.saveHabits(_habits);
      notifyListeners();
    }
  }

  Future<void> unarchiveHabit(String id) async {
    final idx = _habits.indexWhere((h) => h.id == id);
    if (idx != -1) {
      _habits[idx] = _habits[idx].copyWith(status: HabitStatus.active);
      await _storage.saveHabits(_habits);
      notifyListeners();
    }
  }

  Future<LevelUpResult> completeHabit(String id) async {
    final idx = _habits.indexWhere((h) => h.id == id);
    if (idx == -1) {
      return LevelUpResult(didLevelUp: false, newLevel: _questProvider.hunter.level);
    }

    final habit = _habits[idx];
    if (habit.isCompletedToday) {
      return LevelUpResult(didLevelUp: false, newLevel: _questProvider.hunter.level);
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    int newStreak = 1;
    if (habit.lastCompletedDate != null) {
      final lastDay = DateTime(
        habit.lastCompletedDate!.year,
        habit.lastCompletedDate!.month,
        habit.lastCompletedDate!.day,
      );
      if (lastDay == yesterday) {
        newStreak = habit.currentStreak + 1;
      } else if (lastDay == today) {
        newStreak = habit.currentStreak;
      }
    }

    final newLongest =
        newStreak > habit.longestStreak ? newStreak : habit.longestStreak;

    _habits[idx] = habit.copyWith(
      lastCompletedDate: now,
      currentStreak: newStreak,
      longestStreak: newLongest,
      totalCompletions: habit.totalCompletions + 1,
      completionHistory: [...habit.completionHistory, today],
    );

    await _storage.saveHabits(_habits);
    final result = await _questProvider.awardExternalXp(habit.xpReward);
    notifyListeners();
    return result;
  }

  List<Habit> _defaultHabits() => [
        Habit(
          title: 'Drink 2L Water',
          description: 'Stay hydrated throughout the day.',
          xpReward: 50,
          rarity: QuestRarity.common,
          tags: ['HEALTH'],
        ),
        Habit(
          title: '10m Mindfulness',
          description: 'Clear your mind and reset focus.',
          xpReward: 75,
          rarity: QuestRarity.rare,
          tags: ['FOCUS'],
          repeatConfig: const RepeatConfig(
            frequency: RepeatFrequency.weekly,
            weekdays: [1, 2, 3, 4, 5],
          ),
        ),
      ];
}
