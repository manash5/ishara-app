import '../../../core/config/game_rules.dart';
import 'entities/exercise.dart';
import 'entities/lesson.dart';
import 'entities/lesson_result.dart';

/// What the learner sees after finishing [lesson] while the completion waits
/// in the offline queue: the same rules the server applies (game-rules.md),
/// from what the app knows. The server's numbers replace it once it syncs.
///
/// [streakDays] (the streak today: 0 after a missed day) and [heartsBefore]
/// come from the cached profile. The first lesson of a day
/// ([practisedToday] false) extends the streak, as the server will.
///
LessonResult provisionalLessonResult({
  required Lesson lesson,
  required LessonAttempt attempt,
  required int streakDays,
  required int heartsBefore,
  bool practisedToday = true,
}) {
  final graded = lesson.exercises.where((e) => e is! WatchExercise).length;
  final newSlugs = [
    for (final e in lesson.exercises.whereType<WatchExercise>()) ?e.signSlug,
  ];
  final bySlug = {for (final s in lesson.signs) s.slug: s};
  final signs = [for (final slug in newSlugs) ?bySlug[slug]];
  return LessonResult(
    lessonId: lesson.id,
    clientEventId: attempt.clientEventId,
    xpEarned:
        GameRules.lessonXp +
        (attempt.mistakes == 0 ? GameRules.perfectBonus : 0),
    accuracy: graded == 0
        ? 1
        : ((graded - attempt.mistakes).clamp(0, graded)) / graded,
    duration: attempt.duration,
    newSignCount: signs.length,
    signs: signs,
    streakExtended: !practisedToday,
    streakDays: practisedToday ? streakDays : streakDays + 1,
    hearts: (heartsBefore - attempt.mistakes).clamp(0, GameRules.maxHearts),
    completedAt: attempt.completedAt,
  );
}
