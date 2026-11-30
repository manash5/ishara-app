import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/error/app_exception.dart';
import 'package:ishara_app/core/error/failure.dart';
import 'package:ishara_app/core/error/result.dart';
import 'package:ishara_app/core/services/storage/hive_service.dart';
import 'package:ishara_app/features/dictionary/data/datasources/sign_local_data_source.dart';
import 'package:ishara_app/features/dictionary/data/datasources/sign_remote_data_source.dart';
import 'package:ishara_app/features/dictionary/data/models/sign_dto.dart';
import 'package:ishara_app/features/dictionary/data/repositories/sign_repository_impl.dart';
import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mock_api.dart';
import '../../../../helpers/test_hive.dart';

class _MockRemote extends Mock implements SignRemoteDataSource {}

class _MockLocal extends Mock implements SignLocalDataSource {}

const _a = SignDto(
  id: 'id-a',
  slug: 'a',
  kind: 'letter',
  category: 'vowel',
  meaningEn: 'a',
  glyph: 'अ',
);
const _ka = SignDto(
  id: 'id-ka',
  slug: 'ka',
  kind: 'letter',
  category: 'consonant',
  meaningEn: 'ka',
  glyph: 'क',
);
const _namaste = SignDto(
  id: 'id-namaste',
  slug: 'namaste',
  kind: 'word',
  category: 'greeting',
  meaningEn: 'Namaste',
);

CacheEntry<List<SignDto>> _entry(List<SignDto> signs) =>
    CacheEntry(signs, DateTime.utc(2026));

List<String> _slugs(Result<List<Sign>> r) => [
  for (final s in r.valueOrNull ?? const <Sign>[]) s.slug,
];

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late SignRepositoryImpl repo;

  setUpAll(() => registerFallbackValue(<SignDto>[]));

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repo = SignRepositoryImpl(remote, local);
    when(() => local.writeSigns(any())).thenAnswer((_) async {});
  });

  group('watchSigns', () {
    test(
      'cache hit: emits the cache, then refreshes and rewrites it',
      () async {
        when(() => local.readSigns()).thenReturn(_entry([_a]));
        when(() => remote.fetchAll()).thenAnswer((_) async => [_a, _ka]);

        final results = await repo.watchSigns().toList();

        expect(results.map(_slugs), [
          ['a'],
          ['a', 'ka'],
        ]);
        verify(() => local.writeSigns([_a, _ka])).called(1);
      },
    );

    test('cache miss: emits only the fresh list', () async {
      when(() => local.readSigns()).thenReturn(null);
      when(() => remote.fetchAll()).thenAnswer((_) async => [_ka]);

      final results = await repo.watchSigns().toList();

      expect(results.map(_slugs), [
        ['ka'],
      ]);
    });

    test('a kind filter is sent to the API and not cached', () async {
      when(() => local.readSigns()).thenReturn(null);
      when(() => remote.fetchAll(kind: SignKind.word))
          .thenAnswer((_) async => [_namaste]);

      final results = await repo.watchSigns(kind: SignKind.word).toList();

      expect(results.map(_slugs), [
        ['namaste'],
      ]);
      verify(() => remote.fetchAll(kind: SignKind.word)).called(1);
      verifyNever(() => local.writeSigns(any()));
    });

    test('a kind filter shows only that kind from the cache first', () async {
      when(() => local.readSigns()).thenReturn(_entry([_a, _namaste]));
      when(() => remote.fetchAll(kind: SignKind.letter))
          .thenThrow(const NetworkException());

      final results = await repo.watchSigns(kind: SignKind.letter).toList();

      expect(results.map(_slugs), [
        ['a'],
      ]);
    });

    test('remote error with cache: keeps the cache, no error', () async {
      when(() => local.readSigns()).thenReturn(_entry([_a]));
      when(() => remote.fetchAll()).thenThrow(const NetworkException());

      final results = await repo.watchSigns().toList();

      expect(results, hasLength(1));
      expect(_slugs(results.single), ['a']);
      verifyNever(() => local.writeSigns(any()));
    });

    test('remote error without cache: emits the failure', () async {
      when(() => local.readSigns()).thenReturn(null);
      when(() => remote.fetchAll()).thenThrow(const ServerException());

      final results = await repo.watchSigns().toList();

      expect((results.single as Err).failure, isA<ServerFailure>());
    });

    test('an unreadable cache counts as a miss', () async {
      when(() => local.readSigns()).thenThrow(const CacheException());
      when(() => remote.fetchAll()).thenAnswer((_) async => [_ka]);

      final results = await repo.watchSigns().toList();

      expect(results.map(_slugs), [
        ['ka'],
      ]);
    });

    test('a failed cache write still emits the fresh list', () async {
      when(() => local.readSigns()).thenReturn(null);
      when(() => remote.fetchAll()).thenAnswer((_) async => [_ka]);
      when(() => local.writeSigns(any())).thenThrow(const CacheException());

      final results = await repo.watchSigns().toList();

      expect(_slugs(results.single), ['ka']);
    });

    test('a sign the app cannot map becomes an UnknownFailure', () async {
      when(() => local.readSigns()).thenReturn(null);
      when(() => remote.fetchAll())
          .thenAnswer((_) async => [_a.copyWith(category: 'numbers')]);

      final results = await repo.watchSigns().toList();

      expect((results.single as Err).failure, isA<UnknownFailure>());
    });
  });

  group('watchSign', () {
    final fresh = _namaste.copyWith(
      howTo: 'Step one.',
      videoUrl: 'https://cdn.test/namaste.mp4?token=x',
    );

    test('emits the cached entry, then the fresh sign with its URLs', () async {
      when(() => local.readSigns()).thenReturn(_entry([_namaste, _ka]));
      when(() => remote.fetchSign('namaste')).thenAnswer((_) async => fresh);

      final results = await repo.watchSign('namaste').toList();

      expect(results, hasLength(2));
      expect(results.first.valueOrNull!.howTo, isNull);
      expect(results.first.valueOrNull!.videoUrl, isNull);
      expect(results.last.valueOrNull!.howTo, 'Step one.');
      expect(results.last.valueOrNull!.videoUrl, fresh.videoUrl);
    });

    test('not cached: emits only the fresh sign', () async {
      when(() => local.readSigns()).thenReturn(_entry([_ka]));
      when(() => remote.fetchSign('namaste')).thenAnswer((_) async => fresh);

      final results = await repo.watchSign('namaste').toList();

      expect(results.single.valueOrNull!.slug, 'namaste');
    });

    test('offline with a cached entry: keeps it', () async {
      when(() => local.readSigns()).thenReturn(_entry([_namaste]));
      when(() => remote.fetchSign('namaste'))
          .thenThrow(const NetworkException());

      final results = await repo.watchSign('namaste').toList();

      expect(results.single.valueOrNull!.slug, 'namaste');
    });

    test('error without a cached entry: emits the failure', () async {
      when(() => local.readSigns()).thenReturn(null);
      when(() => remote.fetchSign('namaste'))
          .thenThrow(const ServerException());

      final results = await repo.watchSign('namaste').toList();

      expect((results.single as Err).failure, isA<ServerFailure>());
    });

    test('404 is a NotFoundFailure, even after a cached entry', () async {
      when(() => local.readSigns()).thenReturn(_entry([_namaste]));
      when(() => remote.fetchSign('namaste'))
          .thenThrow(const NotFoundException());

      final results = await repo.watchSign('namaste').toList();

      expect(results, hasLength(2));
      expect((results.last as Err).failure, isA<NotFoundFailure>());
    });
  });

  group('with the mock API and Hive', () {
    SignRepositoryImpl real() => SignRepositoryImpl(
      SignRemoteDataSource(mockApiClient()),
      SignLocalDataSource(TestHive.instance),
    );

    test('fetches every page, in order, and caches them', () async {
      final signs = (await real().watchSigns().last).getOrThrow();

      expect(signs, hasLength(11));
      expect(signs.first.slug, 'a');
      expect(signs.last.slug, 'good_morning');
      expect(
        SignLocalDataSource(TestHive.instance).readSigns()!.value,
        hasLength(11),
      );
    });

    test('signed media URLs are never cached', () async {
      when(remote.fetchAll).thenAnswer(
        (_) async => [
          _namaste.copyWith(
            animationUrl: 'https://cdn.test/n.webp?token=secret',
            posterUrl: 'https://cdn.test/n-poster.webp?token=secret',
            videoUrl: 'https://cdn.test/n.mp4?token=secret',
          ),
        ],
      );
      final withHive = SignRepositoryImpl(
        remote,
        SignLocalDataSource(TestHive.instance),
      );

      final fresh = (await withHive.watchSigns().last).getOrThrow();

      // The fresh list keeps the URLs for playback; the cache never does.
      expect(fresh.single.videoUrl, isNotNull);
      final raw = TestHive.instance.cache.get(SignLocalDataSource.cacheKey);
      expect(raw, isNotNull);
      expect('$raw', isNot(contains('cdn.test')));
    });

    test('an unknown sign is a NotFoundFailure', () async {
      final result = await real().watchSign('xyz').last;
      expect((result as Err).failure, isA<NotFoundFailure>());
    });

    test('the Namaste detail has no invented NSL text', () async {
      final namaste = (await real().watchSign(FixtureIds.namasteSlug).last)
          .getOrThrow();
      expect(namaste.category, SignCategory.greeting);
      expect(namaste.verification, SignVerification.placeholder);
      expect(namaste.howTo, isNull);
      expect(namaste.howToSteps, isEmpty);
    });
  });
}
