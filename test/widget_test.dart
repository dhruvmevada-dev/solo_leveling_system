import 'package:flutter_test/flutter_test.dart';
import 'package:solo_leveling_system/data/models/quest.dart';
import 'package:solo_leveling_system/data/models/inbox_item.dart';
import 'package:solo_leveling_system/data/models/habit.dart';
import 'package:solo_leveling_system/data/services/sample_data_factory.dart';

void main() {
  test('Quest JSON & txt export preserve core fields', () {
    final q = Quest(title: 'Deep Work', xpReward: 200);
    final decoded = Quest.fromJson(q.toJson());
    expect(decoded.title, 'Deep Work');
    expect(decoded.xpReward, 200);
    expect(q.toTxt(), contains('QUEST: Deep Work'));
  });

  test('InboxItem auto-detects URLs', () {
    final item = InboxItem(content: 'Check this https://instagram.com/p/abc');
    expect(item.hasLink, true);
    expect(item.displayLabel, 'Instagram');
  });

  test('Habit tracks lastPenaltyDate to avoid duplicate penalties', () {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final h = Habit(
      title: 'Read',
      hasPenalty: true,
      lastPenaltyDate: yesterday,
    );
    expect(h.wasPenalizedForDay(yesterday), true);
  });

  test('SampleDataFactory generates 1L/2E/3R/5C for quests, habits, todos', () {
    final bundle = SampleDataFactory.create();
    expect(bundle.quests.length, 11);
    expect(bundle.habits.length, 11);
    expect(bundle.todos.length, 11);
    expect(bundle.notes.length, 5);
    expect(bundle.reminders.length, 5);
    expect(bundle.inbox.length, 5);

    expect(bundle.quests.where((e) => e.rarity == QuestRarity.legendary).length, 1);
    expect(bundle.quests.where((e) => e.rarity == QuestRarity.epic).length, 2);
    expect(bundle.quests.where((e) => e.rarity == QuestRarity.rare).length, 3);
    expect(bundle.quests.where((e) => e.rarity == QuestRarity.common).length, 5);

    expect(bundle.habits.where((e) => e.rarity == QuestRarity.legendary).length, 1);
    expect(bundle.habits.where((e) => e.rarity == QuestRarity.epic).length, 2);
    expect(bundle.habits.where((e) => e.rarity == QuestRarity.rare).length, 3);
    expect(bundle.habits.where((e) => e.rarity == QuestRarity.common).length, 5);

    expect(bundle.todos.where((e) => e.rarity == QuestRarity.legendary).length, 1);
    expect(bundle.todos.where((e) => e.rarity == QuestRarity.epic).length, 2);
    expect(bundle.todos.where((e) => e.rarity == QuestRarity.rare).length, 3);
    expect(bundle.todos.where((e) => e.rarity == QuestRarity.common).length, 5);

    expect(bundle.quests.every((q) => SampleDataFactory.isSampleId(q.id)), true);
  });
}
