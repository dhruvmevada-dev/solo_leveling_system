import 'package:flutter_test/flutter_test.dart';
import 'package:solo_leveling_system/data/models/quest.dart';
import 'package:solo_leveling_system/data/models/inbox_item.dart';
import 'package:solo_leveling_system/data/models/habit.dart';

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
}
