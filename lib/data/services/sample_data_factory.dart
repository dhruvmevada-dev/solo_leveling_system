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

  static SampleDataBundle create() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // 7-day sample XP history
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
      totalQuestsCompleted: 1,
      totalPenaltiesFaced: 1,
      totalPenaltiesCompleted: 0,
      streakDays: 5,
      lastActiveDate: now,
      xpHistory: xpHistory,
    );

    final quests = [
      Quest(
        id: '${samplePrefix}quest_1',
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
        id: '${samplePrefix}quest_2',
        title: 'Morning Strength Training',
        description: '45 minutes resistance training and mobility warm-up.',
        xpReward: 150,
        deadline: now.add(const Duration(days: 1)),
        rarity: QuestRarity.rare,
        tags: ['HEALTH'],
      ),
      Quest(
        id: '${samplePrefix}quest_3',
        title: 'Build Personal System',
        description: 'Ship a clean feature on your side project at your own pace.',
        xpReward: 500,
        deadline: null,
        rarity: QuestRarity.legendary,
        tags: ['PROJECT', 'DEV'],
      ),
      Quest(
        id: '${samplePrefix}quest_4',
        title: 'Read 20 Pages',
        description: 'Read 20 pages of non-fiction before bed.',
        xpReward: 100,
        rarity: QuestRarity.common,
        status: QuestStatus.completed,
        completedAt: now.subtract(const Duration(hours: 3)),
        tags: ['LEARNING'],
      ),
      Quest(
        id: '${samplePrefix}quest_5',
        title: 'PENALTY: 30m extra focus review',
        description: 'Complete this penalty within 24 hours to avoid escalation.',
        xpReward: 75,
        deadline: now.add(const Duration(hours: 18)),
        rarity: QuestRarity.common,
        status: QuestStatus.penalty,
        tags: ['PENALTY'],
        xpPenaltyOnExpiry: 75,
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

    final habits = [
      Habit(
        id: '${samplePrefix}habit_1',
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
        id: '${samplePrefix}habit_2',
        title: '15m Morning Meditation',
        description: 'Clear your mind before checking your phone.',
        xpReward: 60,
        rarity: QuestRarity.rare,
        tags: ['MINDSET'],
        currentStreak: 5,
        longestStreak: 8,
        totalCompletions: 18,
        lastCompletedDate: now,
        completionHistory: history5,
      ),
      Habit(
        id: '${samplePrefix}habit_3',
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
        id: '${samplePrefix}habit_4',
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
        id: '${samplePrefix}habit_5',
        title: 'Zero Sugar Day',
        description: 'Avoid processed sugar for the entire day.',
        xpReward: 150,
        rarity: QuestRarity.legendary,
        tags: ['DISCIPLINE'],
        currentStreak: 9,
        longestStreak: 9,
        totalCompletions: 9,
      ),
    ];

    final todos = [
      TodoItem(
        id: '${samplePrefix}todo_1',
        title: 'Clean desk & workspace',
        notes: 'Organize cables and wipe monitor.',
        rarity: QuestRarity.common,
        dueDate: DateTime(now.year, now.month, now.day, 19, 0),
        xpReward: 20,
      ),
      TodoItem(
        id: '${samplePrefix}todo_2',
        title: 'Prepare weekly sprint plan',
        notes: 'Pick top 3 priorities for the week.',
        rarity: QuestRarity.epic,
        dueDate: now.add(const Duration(days: 1)),
        xpReward: 45,
      ),
      TodoItem(
        id: '${samplePrefix}todo_3',
        title: 'Ship v2 app release',
        rarity: QuestRarity.legendary,
        xpReward: 80,
      ),
      TodoItem(
        id: '${samplePrefix}todo_4',
        title: 'Buy groceries',
        isDone: true,
        rarity: QuestRarity.common,
        xpReward: 20,
        completedAt: now.subtract(const Duration(hours: 5)),
      ),
      TodoItem(
        id: '${samplePrefix}todo_5',
        title: 'Reply to mentor email',
        isDone: true,
        rarity: QuestRarity.rare,
        xpReward: 30,
        completedAt: now.subtract(const Duration(days: 1)),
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
