import '../models/habit.dart';
import '../models/hunter.dart';
import '../models/inbox_item.dart';
import '../models/note_item.dart';
import '../models/quest.dart';
import '../models/reminder.dart';
import '../models/todo_item.dart';

class SampleDataBundle {
  final Hunter hunter;
  final List<Quest> quests;
  final List<Habit> habits;
  final List<TodoItem> todos;
  final List<NoteItem> notes;
  final List<Reminder> reminders;
  final List<InboxItem> inbox;

  const SampleDataBundle({
    required this.hunter,
    required this.quests,
    required this.habits,
    required this.todos,
    required this.notes,
    required this.reminders,
    required this.inbox,
  });
}

class SampleDataFactory {
  static const String samplePrefix = 'sample_';

  static bool isSampleId(String id) => id.startsWith(samplePrefix);

  /// Creates sample data with:
  /// - Quests (11): 1 Legendary, 2 Epic, 3 Rare, 5 Common
  /// - Habits (11): 1 Legendary, 2 Epic, 3 Rare, 5 Common
  /// - Todos  (11): 1 Legendary, 2 Epic, 3 Rare, 5 Common
  /// - Notes (5), Reminders (5), Inbox (5)
  static SampleDataBundle create() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final xpHistory = <DateTime, int>{
      today.subtract(const Duration(days: 6)): 120,
      today.subtract(const Duration(days: 5)): 200,
      today.subtract(const Duration(days: 4)): 90,
      today.subtract(const Duration(days: 3)): 310,
      today.subtract(const Duration(days: 2)): 180,
      today.subtract(const Duration(days: 1)): 260,
      today: 150,
    };

    final hunter = Hunter(
      name: 'Hunter',
      title: 'Ifrit Initiate',
      level: 1,
      currentXp: 550,
      rank: HunterRank.e,
      totalQuestsCompleted: 2,
      totalPenaltiesFaced: 1,
      totalPenaltiesCompleted: 0,
      streakDays: 5,
      lastActiveDate: now,
      xpHistory: xpHistory,
    );

    // ── Quests: 1 Legendary, 2 Epic, 3 Rare, 5 Common ────────
    final quests = [
      // 1 Legendary
      Quest(
        id: '${samplePrefix}quest_l1',
        title: 'Build Personal System v2',
        description: 'Ship a major personal project milestone at your own pace.',
        xpReward: 600,
        deadline: null,
        rarity: QuestRarity.legendary,
        tags: ['PROJECT', 'DEV'],
      ),
      // 2 Epics
      Quest(
        id: '${samplePrefix}quest_e1',
        title: 'Deep Work Session',
        description: 'Complete 2 hours of focused work with zero distractions.',
        xpReward: 250,
        deadline: DateTime(now.year, now.month, now.day, 23, 59),
        rarity: QuestRarity.epic,
        tags: ['FOCUS', 'WORK'],
        hasPenalty: true,
        penaltyXp: 50,
        penaltyDescription: '30m extra focus review',
      ),
      Quest(
        id: '${samplePrefix}quest_e2',
        title: 'Weekly System Review',
        description: 'Audit goals, clean inbox, and plan next week.',
        xpReward: 220,
        deadline: now.add(const Duration(days: 2)),
        rarity: QuestRarity.epic,
        tags: ['PLANNING'],
      ),
      // 3 Rares
      Quest(
        id: '${samplePrefix}quest_r1',
        title: 'Morning Strength Training',
        description: '45 minutes resistance training and mobility warm-up.',
        xpReward: 150,
        deadline: now.add(const Duration(days: 1)),
        rarity: QuestRarity.rare,
        tags: ['HEALTH'],
      ),
      Quest(
        id: '${samplePrefix}quest_r2',
        title: 'Study System Design',
        description: 'Summarize 2 chapters and draw architecture notes.',
        xpReward: 140,
        deadline: now.add(const Duration(days: 3)),
        rarity: QuestRarity.rare,
        tags: ['LEARNING'],
      ),
      Quest(
        id: '${samplePrefix}quest_r3',
        title: 'Zero Inbox Sweep',
        description: 'Process all pending emails and messages.',
        xpReward: 120,
        rarity: QuestRarity.rare,
        status: QuestStatus.completed,
        completedAt: now.subtract(const Duration(hours: 6)),
        tags: ['ADMIN'],
      ),
      // 5 Commons
      Quest(
        id: '${samplePrefix}quest_c1',
        title: 'PENALTY: 30m extra focus review',
        description: 'Complete this penalty within 24 hours to avoid escalation.',
        xpReward: 75,
        deadline: now.add(const Duration(hours: 18)),
        rarity: QuestRarity.common,
        status: QuestStatus.penalty,
        tags: ['PENALTY'],
        xpPenaltyOnExpiry: 75,
      ),
      Quest(
        id: '${samplePrefix}quest_c2',
        title: '30m Evening Walk',
        description: 'Outdoor walk without podcasts or phone scrolling.',
        xpReward: 80,
        deadline: DateTime(now.year, now.month, now.day, 22, 0),
        rarity: QuestRarity.common,
        tags: ['HEALTH'],
      ),
      Quest(
        id: '${samplePrefix}quest_c3',
        title: 'Organize Workspace',
        description: 'Clear desk and reset setup for tomorrow.',
        xpReward: 60,
        rarity: QuestRarity.common,
        tags: ['HOME'],
      ),
      Quest(
        id: '${samplePrefix}quest_c4',
        title: 'Read 20 Pages',
        description: 'Read 20 pages of non-fiction before bed.',
        xpReward: 90,
        rarity: QuestRarity.common,
        status: QuestStatus.completed,
        completedAt: now.subtract(const Duration(hours: 3)),
        tags: ['LEARNING'],
      ),
      Quest(
        id: '${samplePrefix}quest_c5',
        title: 'Log Daily Nutrition',
        description: 'Track meals and protein intake.',
        xpReward: 50,
        rarity: QuestRarity.common,
        status: QuestStatus.failed,
        tags: ['HEALTH'],
      ),
    ];

    final history14 = List.generate(
      14,
      (i) => today.subtract(Duration(days: i + 1)),
    );
    final history5 = List.generate(
      5,
      (i) => today.subtract(Duration(days: i)),
    );

    // ── Habits: 1 Legendary, 2 Epic, 3 Rare, 5 Common ────────
    final habits = [
      // 1 Legendary
      Habit(
        id: '${samplePrefix}habit_l1',
        title: 'Zero Sugar Day',
        description: 'Avoid processed sugar for the entire day.',
        xpReward: 150,
        rarity: QuestRarity.legendary,
        tags: ['DISCIPLINE'],
        currentStreak: 9,
        longestStreak: 9,
        totalCompletions: 9,
      ),
      // 2 Epics
      Habit(
        id: '${samplePrefix}habit_e1',
        title: 'Gym Workout',
        description: 'Strength & conditioning session.',
        xpReward: 120,
        rarity: QuestRarity.epic,
        tags: ['FITNESS'],
        repeatConfig: const RepeatConfig(
          frequency: RepeatFrequency.weekly,
          weekdays: [1, 3, 5],
        ),
        currentStreak: 6,
        longestStreak: 10,
        totalCompletions: 22,
        hasPenalty: true,
        penaltyDescription: '50 pushups',
        penaltyXpDeduction: 40,
      ),
      Habit(
        id: '${samplePrefix}habit_e2',
        title: '90m Deep Focus Block',
        description: 'Single-tasking on your highest priority work.',
        xpReward: 110,
        rarity: QuestRarity.epic,
        tags: ['FOCUS'],
        currentStreak: 4,
        longestStreak: 7,
        totalCompletions: 15,
      ),
      // 3 Rares
      Habit(
        id: '${samplePrefix}habit_r1',
        title: '15m Morning Meditation',
        description: 'Clear your mind before checking your phone.',
        xpReward: 65,
        rarity: QuestRarity.rare,
        tags: ['MINDSET'],
        currentStreak: 5,
        longestStreak: 8,
        totalCompletions: 18,
        lastCompletedDate: now,
        completionHistory: history5,
      ),
      Habit(
        id: '${samplePrefix}habit_r2',
        title: 'Review Flashcards',
        description: 'Spaced repetition practice every 2 days.',
        xpReward: 75,
        rarity: QuestRarity.rare,
        tags: ['STUDY'],
        repeatConfig: const RepeatConfig(
          frequency: RepeatFrequency.custom,
          everyNDays: 2,
        ),
        currentStreak: 3,
        longestStreak: 7,
        totalCompletions: 12,
      ),
      Habit(
        id: '${samplePrefix}habit_r3',
        title: 'No Screens After 11 PM',
        description: 'Protect sleep quality and recovery.',
        xpReward: 70,
        rarity: QuestRarity.rare,
        tags: ['SLEEP'],
        currentStreak: 2,
        longestStreak: 6,
        totalCompletions: 10,
      ),
      // 5 Commons
      Habit(
        id: '${samplePrefix}habit_c1',
        title: 'Drink 2L Water',
        description: 'Stay hydrated throughout the day.',
        xpReward: 50,
        rarity: QuestRarity.common,
        tags: ['HEALTH'],
        currentStreak: 14,
        longestStreak: 14,
        totalCompletions: 14,
        lastCompletedDate: today.subtract(const Duration(days: 1)),
        completionHistory: history14,
      ),
      Habit(
        id: '${samplePrefix}habit_c2',
        title: '10m Mobility Stretch',
        description: 'Hip, shoulder, and spine mobility.',
        xpReward: 40,
        rarity: QuestRarity.common,
        tags: ['HEALTH'],
        currentStreak: 3,
        longestStreak: 5,
        totalCompletions: 11,
      ),
      Habit(
        id: '${samplePrefix}habit_c3',
        title: 'Evening Journal',
        description: 'Write 3 wins and 1 lesson from today.',
        xpReward: 45,
        rarity: QuestRarity.common,
        tags: ['MINDSET'],
        currentStreak: 4,
        longestStreak: 9,
        totalCompletions: 16,
      ),
      Habit(
        id: '${samplePrefix}habit_c4',
        title: 'Make Bed Immediately',
        description: 'Start the morning with order.',
        xpReward: 30,
        rarity: QuestRarity.common,
        tags: ['ROUTINE'],
        currentStreak: 7,
        longestStreak: 12,
        totalCompletions: 25,
        lastCompletedDate: now,
        completionHistory: history5,
      ),
      Habit(
        id: '${samplePrefix}habit_c5',
        title: 'Take Vitamins',
        description: 'Daily supplements with breakfast.',
        xpReward: 25,
        rarity: QuestRarity.common,
        tags: ['HEALTH'],
        currentStreak: 6,
        longestStreak: 11,
        totalCompletions: 20,
      ),
    ];

    // ── Todos: 1 Legendary, 2 Epic, 3 Rare, 5 Common ─────────
    final todos = [
      // 1 Legendary
      TodoItem(
        id: '${samplePrefix}todo_l1',
        title: 'Ship v2 app release',
        notes: 'Run final QA and publish build.',
        rarity: QuestRarity.legendary,
        dueDate: now.add(const Duration(days: 3)),
        xpReward: 100,
      ),
      // 2 Epics
      TodoItem(
        id: '${samplePrefix}todo_e1',
        title: 'Prepare weekly sprint plan',
        notes: 'Pick top 3 priorities for the week.',
        rarity: QuestRarity.epic,
        dueDate: now.add(const Duration(days: 1)),
        xpReward: 50,
      ),
      TodoItem(
        id: '${samplePrefix}todo_e2',
        title: 'Refactor CSV export flow',
        notes: 'Verify backup import/export edge cases.',
        rarity: QuestRarity.epic,
        xpReward: 45,
      ),
      // 3 Rares
      TodoItem(
        id: '${samplePrefix}todo_r1',
        title: 'Book dental checkup',
        rarity: QuestRarity.rare,
        dueDate: now.add(const Duration(days: 2)),
        xpReward: 30,
      ),
      TodoItem(
        id: '${samplePrefix}todo_r2',
        title: 'Update resume & portfolio',
        rarity: QuestRarity.rare,
        xpReward: 35,
      ),
      TodoItem(
        id: '${samplePrefix}todo_r3',
        title: 'Reply to mentor email',
        isDone: true,
        rarity: QuestRarity.rare,
        xpReward: 30,
        completedAt: now.subtract(const Duration(days: 1)),
      ),
      // 5 Commons
      TodoItem(
        id: '${samplePrefix}todo_c1',
        title: 'Clean desk & workspace',
        notes: 'Organize cables and wipe monitor.',
        rarity: QuestRarity.common,
        dueDate: DateTime(now.year, now.month, now.day, 19, 0),
        xpReward: 20,
      ),
      TodoItem(
        id: '${samplePrefix}todo_c2',
        title: 'Water indoor plants',
        rarity: QuestRarity.common,
        xpReward: 15,
      ),
      TodoItem(
        id: '${samplePrefix}todo_c3',
        title: 'Refill coffee beans',
        rarity: QuestRarity.common,
        xpReward: 15,
      ),
      TodoItem(
        id: '${samplePrefix}todo_c4',
        title: 'Buy groceries',
        isDone: true,
        rarity: QuestRarity.common,
        xpReward: 20,
        completedAt: now.subtract(const Duration(hours: 5)),
      ),
      TodoItem(
        id: '${samplePrefix}todo_c5',
        title: 'Back up photos to drive',
        isDone: true,
        rarity: QuestRarity.common,
        xpReward: 20,
        completedAt: now.subtract(const Duration(hours: 9)),
      ),
    ];

    final notes = [
      NoteItem(
        id: '${samplePrefix}note_1',
        title: 'Flutter Architecture Notes',
        content:
            'Keep data models clean, store everything in CSV, and separate core widgets from feature screens.',
        tags: ['DEV', 'FLUTTER'],
        isPinned: true,
      ),
      NoteItem(
        id: '${samplePrefix}note_2',
        title: 'Ifrit System Principles',
        content:
            '1. Small consistent wins beat rare bursts.\n2. Never ignore a penalty quest.\n3. Export CSV weekly.',
        tags: ['SYSTEM'],
        isPinned: true,
      ),
      NoteItem(
        id: '${samplePrefix}note_3',
        title: 'Book Takeaways: Atomic Habits',
        content: 'Make good habits obvious, attractive, easy, and satisfying.',
        tags: ['READING'],
      ),
      NoteItem(
        id: '${samplePrefix}note_4',
        title: 'Workout Split A/B',
        content: 'Day A: Push + Core\nDay B: Pull + Legs',
        tags: ['FITNESS'],
      ),
      NoteItem(
        id: '${samplePrefix}note_5',
        title: 'Weekend Project Ideas',
        content: 'CLI CSV visualizer, habit streak widget, Pomodoro timer.',
        tags: ['IDEAS'],
      ),
    ];

    final reminders = [
      Reminder(
        id: '${samplePrefix}reminder_1',
        title: 'Drink water before coffee',
        note: 'Keep a glass ready on your nightstand.',
        category: ReminderCategory.health,
        tags: ['MORNING', 'HEALTH'],
        emoji: '💧',
        isPinned: true,
      ),
      Reminder(
        id: '${samplePrefix}reminder_2',
        title: 'Review weekly goals on Sunday',
        note: 'Check completed quests, streaks, and clear your Inbox.',
        category: ReminderCategory.productivity,
        tags: ['WEEKLY'],
        emoji: '📌',
        isPinned: true,
      ),
      Reminder(
        id: '${samplePrefix}reminder_3',
        title: 'Stretch every 90 minutes',
        note: 'Stand up and roll shoulders.',
        category: ReminderCategory.health,
        tags: ['POSTURE'],
        emoji: '🧘',
      ),
      Reminder(
        id: '${samplePrefix}reminder_4',
        title: 'Export CSV backup every Friday',
        note: 'Keep a safe copy in cloud drive.',
        category: ReminderCategory.productivity,
        tags: ['BACKUP'],
        emoji: '⚡',
      ),
      Reminder(
        id: '${samplePrefix}reminder_5',
        title: 'No screens 30m before sleep',
        note: 'Read or journal instead.',
        category: ReminderCategory.personal,
        tags: ['SLEEP'],
        emoji: '💡',
      ),
    ];

    final inbox = [
      InboxItem(
        id: '${samplePrefix}inbox_1',
        content: 'Flutter official docs https://docs.flutter.dev',
      ),
      InboxItem(
        id: '${samplePrefix}inbox_2',
        content: 'UI inspiration reel https://instagram.com/p/demo-ui',
      ),
      InboxItem(
        id: '${samplePrefix}inbox_3',
        content: 'Deep focus synthwave mix https://youtube.com/watch?v=focus',
      ),
      InboxItem(
        id: '${samplePrefix}inbox_4',
        content: 'Try 2-minute cold shower after morning workout',
      ),
      InboxItem(
        id: '${samplePrefix}inbox_5',
        content: 'Plan Sunday meal prep menu',
      ),
    ];

    return SampleDataBundle(
      hunter: hunter,
      quests: quests,
      habits: habits,
      todos: todos,
      notes: notes,
      reminders: reminders,
      inbox: inbox,
    );
  }
}
