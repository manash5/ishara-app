import '../../../../core/services/storage/hive_service.dart';
import '../models/lesson_dto.dart';

/// Lessons cached in Hive (`lesson.<id>`). Throws [CacheException]. The
/// offline queue of finished lessons is the core `SyncQueue`.
///
/// The lesson's signs carry short-lived signed media URLs; they are
/// stripped before caching, so the cache never stores one.
class LessonLocalDataSource {
  const LessonLocalDataSource(this._hive);

  final HiveService _hive;

  static String lessonKey(String lessonId) => 'lesson.$lessonId';

  CacheEntry<LessonDto>? readLesson(String lessonId) => _hive.readCache(
    lessonKey(lessonId),
    (json) => LessonDto.fromJson(json! as Map<String, dynamic>),
  );

  Future<void> writeLesson(String lessonId, LessonDto lesson) => _hive.putCache(
    lessonKey(lessonId),
    lesson
        .copyWith(
          signs: [
            for (final s in lesson.signs)
              s.copyWith(animationUrl: null, posterUrl: null, videoUrl: null),
          ],
        )
        .toJson(),
  );
}
