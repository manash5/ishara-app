import '../../../profile/domain/entities/user_profile.dart';
import '../entities/game_stats.dart';

/// The Streak screen numbers from the learner's stats (`GET /me`, possibly
/// cached): the streak is 0 once a day was missed, even in an old cache.
class GetStreakStats {
  const GetStreakStats();

  StreakStats call(UserProfile profile, {DateTime? now}) {
    final stats = profile.stats;
    final today = now ?? DateTime.now();
    return StreakStats(
      days: stats.streakOn(today),
      longestDays: stats.longestStreakDays,
      practisedToday: stats.practisedOn(today),
      practisedDays: stats.practisedDays,
      todayIndex: stats.todayIndex,
    );
  }
}
