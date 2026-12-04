import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';

/// The hand a learner signs with (mirrors the camera, picks reference videos).
enum Hand { left, right }

/// The learner (`GET /me`). Owned by **profile**; also used by auth (the
/// session user), onboarding, learn (StatsBar), lesson (starting hearts),
/// gamification (streak) and settings.
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String email,
    required String displayName,
    String? avatarUrl,
    required DateTime joinedAt,
    required bool onboardingDone,
    required int dailyGoalMinutes,
    required Hand dominantHand,
    required String timezone,
    required UserStats stats,
  }) = _UserProfile;
}

/// Progress numbers the server computes (game-rules.md).
@freezed
abstract class UserStats with _$UserStats {
  const UserStats._();

  const factory UserStats({
    required int totalXp,

    /// XP this league week (Monday 00:00 Asia/Kathmandu).
    required int weeklyXp,

    /// The streak as the server saw it (0 once a day was missed).
    required int streakDays,
    required int longestStreakDays,

    /// A lesson was completed today (the learner's local day).
    @Default(false) bool streakActiveToday,

    /// Local day (`YYYY-MM-DD`) of the last completed lesson, or null.
    String? lastStreakDate,
    required int hearts,
    required int maxHearts,

    /// When the next heart refills; null when hearts are full.
    DateTime? heartsRefillAt,
    required int signsLearned,

    /// 0–1 share of camera exercises signed correctly.
    required double cameraAccuracy,

    /// Monday of the current week, in the learner's timezone.
    required DateTime weekStart,

    /// XP per day this week, Monday first (7 values).
    required List<int> weekXp,

    /// Index into [weekXp] of today (0 = Monday).
    required int todayIndex,
  }) = _UserStats;

  /// The streak on [now]'s local day: a cached profile can be days old, so
  /// a streak whose last lesson was before yesterday is 0 (a missed day
  /// breaks it, game-rules.md → Streak).
  int streakOn(DateTime now) {
    final last = _parseDay(lastStreakDate);
    if (last == null) return streakDays;
    final gap = _dayOf(now).difference(last).inDays;
    return gap <= 1 ? streakDays : 0;
  }

  /// Whether a lesson was completed on [now]'s local day.
  bool practisedOn(DateTime now) {
    final last = _parseDay(lastStreakDate);
    return last == null ? streakActiveToday : last == _dayOf(now);
  }

  static DateTime _dayOf(DateTime t) => DateTime.utc(t.year, t.month, t.day);

  static DateTime? _parseDay(String? day) {
    if (day == null) return null;
    final d = DateTime.tryParse(day);
    return d == null ? null : DateTime.utc(d.year, d.month, d.day);
  }

  /// Whether the learner practised on each day this week (XP > 0).
  List<bool> get practisedDays => [for (final xp in weekXp) xp > 0];
}
