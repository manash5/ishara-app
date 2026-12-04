import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/gamification/domain/entities/game_stats.dart';
import 'package:ishara_app/features/gamification/domain/usecases/get_streak_stats.dart';

import '../../test_profile.dart';

void main() {
  test('maps the profile stats to the streak', () {
    final stats = const GetStreakStats()(testProfile());
    expect(
      stats,
      const StreakStats(
        days: 12,
        longestDays: 21,
        practisedToday: true,
        practisedDays: [true, true, true, true, true, true, true],
        todayIndex: 6,
      ),
    );
  });

  group('a cached profile on a later day', () {
    final now = DateTime(2026, 12, 4, 9);
    StreakStats on(String? last, {bool activeToday = false}) =>
        const GetStreakStats()(
          testProfile(
            streakDays: 12,
            streakActiveToday: activeToday,
            lastStreakDate: last,
          ),
          now: now,
        );

    test('a lesson today keeps the streak and marks today done', () {
      final s = on('2026-12-04');
      expect((s.days, s.practisedToday), (12, true));
    });

    test('a lesson yesterday keeps the streak; today is still to do', () {
      final s = on('2026-12-03', activeToday: true);
      expect((s.days, s.practisedToday), (12, false));
    });

    test('a missed day breaks the streak to 0', () {
      final s = on('2026-12-02');
      expect((s.days, s.longestDays), (0, 21));
      expect(s.practisedToday, isFalse);
    });

    test('across a month boundary', () {
      final s = const GetStreakStats()(
        testProfile(lastStreakDate: '2026-11-30'),
        now: DateTime(2026, 12, 1, 23, 59),
      );
      expect(s.days, 12);
    });
  });

  test('a day with no XP is not practised', () {
    final stats = const GetStreakStats()(
      testProfile(weekXp: const [10, 0, 5, 0, 0, 0, 0], todayIndex: 2),
    );
    expect(stats.practisedDays, [
      true,
      false,
      true,
      false,
      false,
      false,
      false,
    ]);
    expect(stats.todayIndex, 2);
  });
}
