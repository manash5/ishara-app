import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/utils/async_value_x.dart';
import '../../data/repositories/sign_repository_impl.dart';
import '../../domain/usecases/watch_learned_signs.dart';
import '../../domain/usecases/watch_sign.dart';
import '../../domain/usecases/watch_signs.dart';
import 'dictionary_models.dart';

part 'dictionary_providers.g.dart';

/// [filteredDictionarySigns] under Devanagari-chart headings (see
/// [groupSigns]). With "A–Z" on, one untitled group in alphabetical order.
@riverpod
AsyncValue<List<SignGroup>> groupedDictionarySigns(Ref ref) {
  final alphabetical = ref.watch(dictionarySortAlphabeticalProvider);
  return ref
      .watch(filteredDictionarySignsProvider)
      .mapKeepingError(
        (signs) => alphabetical
            ? [if (signs.isNotEmpty) SignGroup('', signs)]
            : groupSigns(signs),
      );
}

/// All published signs, or only one [kind] (`GET /signs`, every page): the
/// cached list first, then the fresh one. Search, filters and sort run
/// locally over this list, so they are instant and work the same offline.
@riverpod
Stream<List<Sign>> signs(Ref ref, {SignKind? kind}) =>
    WatchSigns(ref.watch(signRepositoryProvider))(kind: kind)
        .map((result) => result.getOrThrow());

/// Slugs of the signs the learner has learned through completed lessons
/// (`GET /me/learned-signs`): the cached set first, then the fresh one.
/// Dictionary and Practice unlock only these. Invalidated when a lesson is
/// recorded, so newly taught signs unlock at once.
@riverpod
Stream<Set<String>> learnedSignSlugs(Ref ref) => WatchLearnedSigns(
  ref.watch(signRepositoryProvider),
)().map((result) => result.getOrThrow());

/// The search box text.
@riverpod
class DictionaryQuery extends _$DictionaryQuery {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

/// The selected filter chip; null = "All".
@riverpod
class DictionaryCategory extends _$DictionaryCategory {
  @override
  SignCategory? build() => null;

  void select(SignCategory? category) => state = category;
}

/// The "A–Z" section action: alphabetical instead of curated order.
@riverpod
class DictionarySortAlphabetical extends _$DictionarySortAlphabetical {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

/// [signs] after search, category filter and sort.
@riverpod
AsyncValue<List<Sign>> filteredDictionarySigns(Ref ref) {
  final query = ref.watch(dictionaryQueryProvider).trim().toLowerCase();
  final category = ref.watch(dictionaryCategoryProvider);
  final alphabetical = ref.watch(dictionarySortAlphabeticalProvider);
  // mapKeepingError: a failed load Riverpod is retrying (loading + error)
  // still renders as the error state.
  return ref.watch(signsProvider()).mapKeepingError((signs) {
    final result = [
      for (final s in signs)
        if ((category == null || s.category == category) &&
            (query.isEmpty || s.title.toLowerCase().contains(query)))
          s,
    ];
    if (alphabetical) {
      result.sort(
        (a, b) =>
            a.meaningEn.toLowerCase().compareTo(b.meaningEn.toLowerCase()),
      );
    }
    return result;
  });
}

/// One sign by slug (`GET /signs/:slug`): the cached list entry first, then
/// the fresh sign with fresh media URLs. Data null when there's no such sign.
@riverpod
Stream<Sign?> signDetail(Ref ref, String slug) =>
    WatchSign(ref.watch(signRepositoryProvider))(slug).map(
      (result) => switch (result) {
        Ok(:final value) => value,
        Err(failure: NotFoundFailure()) => null,
        Err(:final failure) => throw failure,
      },
    );
