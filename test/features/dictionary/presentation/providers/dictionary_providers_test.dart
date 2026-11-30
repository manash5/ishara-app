import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/error/failure.dart';
import 'package:ishara_app/core/error/result.dart';
import 'package:ishara_app/features/dictionary/data/repositories/sign_repository_impl.dart';
import 'package:ishara_app/features/dictionary/domain/repositories/sign_repository.dart';
import 'package:ishara_app/features/dictionary/presentation/providers/dictionary_models.dart';
import 'package:ishara_app/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/sign_builder.dart';

class _MockSignRepository extends Mock implements SignRepository {}

final _namaste = testSign(
  id: 'id-namaste',
  slug: 'namaste',
  kind: SignKind.word,
  category: SignCategory.greeting,
  meaningEn: 'Namaste',
  glyph: null,
);
final _ka = testSign();

void main() {
  late _MockSignRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _MockSignRepository();
    container = ProviderContainer(
      overrides: [signRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  /// Listens to [provider] and lets its stream deliver.
  Future<void> settle<T>(ProviderListenable<T> provider) async {
    container.listen(provider, (_, _) {});
    await pumpEventQueue();
  }

  group('signs', () {
    test('shows the cache, then the fresh list', () async {
      final controller = StreamController<Result<List<Sign>>>();
      addTearDown(controller.close);
      when(() => repository.watchSigns()).thenAnswer((_) => controller.stream);
      await settle(signsProvider());

      controller.add(Ok([_namaste]));
      await pumpEventQueue();
      expect(container.read(signsProvider()).value, [_namaste]);

      controller.add(Ok([_namaste, _ka]));
      await pumpEventQueue();
      expect(container.read(signsProvider()).value, [_namaste, _ka]);
    });

    test('a kind is passed to the repository', () async {
      when(() => repository.watchSigns(kind: SignKind.letter))
          .thenAnswer((_) => Stream.value(Ok([_ka])));
      await settle(signsProvider(kind: SignKind.letter));

      expect(container.read(signsProvider(kind: SignKind.letter)).value, [_ka]);
      verify(() => repository.watchSigns(kind: SignKind.letter)).called(1);
    });

    test('a failure becomes an AsyncError carrying the Failure', () async {
      when(() => repository.watchSigns())
          .thenAnswer((_) => Stream.value(const Err(NetworkFailure())));
      await settle(signsProvider());

      expect(container.read(signsProvider()).error, isA<NetworkFailure>());
      expect(
        container.read(filteredDictionarySignsProvider).error,
        isA<NetworkFailure>(),
      );
    });
  });

  group('filteredDictionarySigns', () {
    setUp(() {
      when(() => repository.watchSigns())
          .thenAnswer((_) => Stream.value(Ok([_namaste, _ka])));
    });

    List<String> titles() => [
      for (final s in container.read(filteredDictionarySignsProvider).value!)
        s.title,
    ];

    test('searches, filters and sorts locally', () async {
      await settle(filteredDictionarySignsProvider);
      expect(titles(), ['Namaste', 'क  ka']);

      container.read(dictionarySortAlphabeticalProvider.notifier).toggle();
      expect(titles(), ['क  ka', 'Namaste']);

      container.read(dictionaryQueryProvider.notifier).setQuery(' NAM ');
      expect(titles(), ['Namaste']);

      // The glyph is searchable too.
      container.read(dictionaryQueryProvider.notifier).setQuery('क');
      expect(titles(), ['क  ka']);

      container.read(dictionaryQueryProvider.notifier).setQuery('');
      container
          .read(dictionaryCategoryProvider.notifier)
          .select(SignCategory.consonant);
      expect(titles(), ['क  ka']);

      // Local only: one load, no further requests.
      verify(() => repository.watchSigns()).called(1);
    });

    test('is loading while the list loads', () {
      when(() => repository.watchSigns())
          .thenAnswer((_) => const Stream.empty());
      expect(container.read(filteredDictionarySignsProvider).isLoading, true);
    });
  });

  group('signDetail', () {
    test('maps the cached sign, then its fresher version', () async {
      when(() => repository.watchSign('namaste')).thenAnswer(
        (_) => Stream.fromIterable([
          Ok(_namaste),
          Ok(_namaste.copyWith(videoUrl: 'https://cdn.test/n.mp4?token=x')),
        ]),
      );
      await settle(signDetailProvider('namaste'));

      final sign = container.read(signDetailProvider('namaste')).value!;
      expect(sign.slug, 'namaste');
      expect(sign.videoUrl, 'https://cdn.test/n.mp4?token=x');
    });

    test('NotFoundFailure is data null ("Sign not found")', () async {
      when(() => repository.watchSign('x'))
          .thenAnswer((_) => Stream.value(const Err(NotFoundFailure())));
      await settle(signDetailProvider('x'));

      final value = container.read(signDetailProvider('x'));
      expect(value.hasValue, isTrue);
      expect(value.value, isNull);
    });

    test('other failures are errors', () async {
      when(() => repository.watchSign('x'))
          .thenAnswer((_) => Stream.value(const Err(ServerFailure())));
      await settle(signDetailProvider('x'));

      expect(
        container.read(signDetailProvider('x')).error,
        isA<ServerFailure>(),
      );
    });
  });
}
