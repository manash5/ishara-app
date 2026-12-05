import '../../../../core/services/storage/hive_service.dart';
import '../models/sign_dto.dart';

/// The dictionary's text list, cached for offline use. The media URLs are
/// short-lived signed URLs, so they are never stored. Throws
/// `CacheException`.
class SignLocalDataSource {
  const SignLocalDataSource(this._hive);

  static const cacheKey = 'dictionary.signs';

  /// The learned sign slugs (`GET /me/learned-signs`).
  static const learnedKey = 'dictionary.learned';

  final HiveService _hive;

  /// The cached list, or null if there is none.
  CacheEntry<List<SignDto>>? readSigns() => _hive.readCache(
    cacheKey,
    (json) => [
      for (final s in json! as List)
        SignDto.fromJson((s as Map).cast<String, dynamic>()),
    ],
  );

  Future<void> writeSigns(List<SignDto> signs) => _hive.putCache(cacheKey, [
    for (final s in signs) _withoutUrls(s).toJson(),
  ]);

  Future<void> clear() => _hive.removeCache(cacheKey);

  /// The cached learned slugs, or null if there are none.
  CacheEntry<Set<String>>? readLearned() => _hive.readCache(
    learnedKey,
    (json) => {for (final s in json! as List) s as String},
  );

  Future<void> writeLearned(Set<String> slugs) =>
      _hive.putCache(learnedKey, (slugs.toList()..sort()));

  static SignDto _withoutUrls(SignDto s) =>
      s.copyWith(animationUrl: null, posterUrl: null, videoUrl: null);
}
