import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/config/game_rules.dart';
import 'package:ishara_app/core/offline/offline_media.dart';
import 'package:ishara_app/core/services/api/mock_api_settings.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/dictionary/data/datasources/sign_local_data_source.dart';
import 'package:ishara_app/features/learn/data/datasources/path_local_data_source.dart';
import 'package:ishara_app/features/learn/data/models/path_dto.dart';
import 'package:ishara_app/features/learn/data/repositories/path_repository_impl.dart';
import 'package:ishara_app/features/lesson/data/datasources/lesson_local_data_source.dart';
import 'package:ishara_app/features/lesson/domain/entities/exercise.dart';
import 'package:ishara_app/features/lesson/domain/entities/lesson_result.dart';
import 'package:ishara_app/features/lesson/domain/provisional_result.dart';
import 'package:ishara_app/features/lesson/presentation/providers/lesson_providers.dart';
import 'package:ishara_app/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:ishara_app/offline_seed.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/mock_api.dart';
import 'helpers/pump_themed.dart';
import 'helpers/test_hive.dart';

void main() {
  late OfflineMedia media;

  setUpAll(() async => media = await OfflineMedia.load(FixtureBundle()));

  group('the bundled starter pack', () {
    test('lists 5 lessons and the 13 vowels, and every file exists', () {
      expect(media.lessonIds, hasLength(5));
      expect(media.mediaSlugs, hasLength(13));
      expect(media.mediaSlugs, containsAll(['a', 'aa', 'i', 'ah']));
      for (final slug in media.mediaSlugs) {
        expect(
          File(media.animationAsset(slug)!).existsSync(),
          isTrue,
          reason: slug,
        );
        expect(
          File(media.posterAsset(slug)!).existsSync(),
          isTrue,
          reason: slug,
        );
      }
      expect(media.animationAsset('ka'), isNull); // not bundled
    });

    test('pubspec.yaml registers every seed and media folder', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/offline_seed/\n'));
      expect(pubspec, contains('- assets/offline_seed/lessons/\n'));
      for (final slug in media.mediaSlugs) {
        expect(
          pubspec,
          contains('- assets/offline_media/$slug/\n'),
          reason: slug,
        );
      }
    });

    test('never contains a signed URL', () {
      for (final f in Directory(
        'assets/offline_seed',
      ).listSync(recursive: true).whereType<File>()) {
        expect(f.readAsStringSync(), isNot(contains('token=')), reason: f.path);
      }
    });
  });

  group('seedOfflineCache', () {
    test(
      'fills the empty cache; every entry parses with the app models',
      () async {
        final hive = TestHive.instance;
        final written = await seedOfflineCache(hive, FixtureBundle(), media);

        expect(written, contains(PathLocalDataSource.cacheKey));
        expect(written, contains(SignLocalDataSource.cacheKey));
        expect(written, contains(ProfileLocalDataSource.cacheKey));
        expect(written.where((k) => k.startsWith('lesson.')), hasLength(5));

        final path = PathLocalDataSource(hive).readPath()!.value.toEntity();
        expect(path, hasLength(8));
        expect(path.first.title, 'Vowels');

        final signs = SignLocalDataSource(hive).readSigns()!.value;
        expect(signs, hasLength(49));
        expect(signs.every((s) => s.animationUrl == null), isTrue);

        for (final id in media.lessonIds) {
          final lesson = LessonLocalDataSource(hive)
              .readLesson(id)!
              .value
              .toEntity();
          expect(lesson.exercises, isNotEmpty, reason: id);
          // Every sign the lesson shows has bundled media.
          for (final s in lesson.signs) {
            expect(media.animationAsset(s.slug), isNotNull, reason: s.slug);
          }
        }

        final profile = ProfileLocalDataSource(hive).read()!.value.toEntity();
        expect(profile.onboardingDone, isTrue);
        expect(profile.stats.totalXp, 0);
      },
    );

    test('never overwrites data fetched from the backend', () async {
      final hive = TestHive.instance;
      await hive.putCache(PathLocalDataSource.cacheKey, {'units': <Object>[]});

      final written = await seedOfflineCache(hive, FixtureBundle(), media);

      expect(written, isNot(contains(PathLocalDataSource.cacheKey)));
      expect(PathLocalDataSource(hive).readPath()!.value.units, isEmpty);
    });

    test('runs again after the cache is cleared (logout)', () async {
      final hive = TestHive.instance;
      hive.afterClear = () => seedOfflineCache(hive, FixtureBundle(), media);
      addTearDown(() => hive.afterClear = null);

      await hive.clearAll();

      expect(hive.cache.containsKey(PathLocalDataSource.cacheKey), isTrue);
    });
  });

  group('completeLocally (offline roadmap)', () {
    PathDto seeded() => PathDto.fromJson(
      jsonDecode(File('assets/offline_seed/path.json').readAsStringSync())
          as Map<String, dynamic>,
    );

    test('completes the lesson, opens the next, counts its signs', () {
      final before = seeded();
      final first = before.units.first.stops.first;
      final second = before.units.first.stops[1];
      expect(first.state, 'current');

      final after = completeLocally(before, first.id);

      final stops = after.units.first.stops;
      expect(stops[0].state, 'completed');
      expect(stops[0].lesson!.state, 'completed');
      expect(stops[1].id, second.id);
      expect(stops[1].state, 'current');
      expect(stops.skip(2).every((s) => s.state == 'locked'), isTrue);
      expect(after.units.first.learnedCount, first.lesson!.signCount);
    });

    test('completing a lesson twice counts its signs once', () {
      final first = seeded().units.first.stops.first;
      final twice = completeLocally(
        completeLocally(seeded(), first.id),
        first.id,
      );
      expect(twice.units.first.learnedCount, first.lesson!.signCount);
    });

    test('the last lesson of a unit opens the first of the next unit', () {
      var path = seeded();
      for (final stop in path.units.first.stops) {
        path = completeLocally(path, stop.id);
      }
      expect(
        path.units.first.stops.every((s) => s.state == 'completed'),
        isTrue,
      );
      expect(path.units[1].stops.first.state, 'current');
    });
  });

  group('provisional result (finished offline)', () {
    test(
      'uses the game rules: XP, accuracy, hearts, the lesson\'s new signs',
      () async {
        final hive = TestHive.instance;
        await seedOfflineCache(hive, FixtureBundle(), media);
        final lesson = LessonLocalDataSource(hive)
            .readLesson(media.lessonIds.first)!
            .value
            .toEntity();
        final graded = lesson.exercises
            .where((e) => e is! WatchExercise)
            .length;

        final perfect = provisionalLessonResult(
          lesson: lesson,
          attempt: LessonAttempt(
            clientEventId: 'e1',
            lessonId: lesson.id,
            mistakes: 0,
            duration: const Duration(seconds: 90),
            completedAt: DateTime.utc(2026, 11, 30),
          ),
          streakDays: 3,
          heartsBefore: 5,
        );
        expect(perfect.xpEarned, GameRules.lessonXp + GameRules.perfectBonus);
        expect(perfect.accuracy, 1);
        expect(perfect.hearts, 5);
        expect(perfect.streakDays, 3);
        expect(perfect.streakExtended, isFalse);
        expect(perfect.signs.map((s) => s.slug), ['a', 'aa', 'i', 'ii']);

        final sloppy = provisionalLessonResult(
          lesson: lesson,
          attempt: LessonAttempt(
            clientEventId: 'e2',
            lessonId: lesson.id,
            mistakes: 2,
            duration: Duration.zero,
            completedAt: DateTime.utc(2026, 11, 30),
          ),
          streakDays: 0,
          heartsBefore: 1,
        );
        expect(sloppy.xpEarned, GameRules.lessonXp);
        expect(sloppy.accuracy, closeTo((graded - 2) / graded, 1e-9));
        expect(sloppy.hearts, 0);

        // The day's first lesson extends the streak (0 after a missed day
        // restarts it at 1), as the server will.
        LessonResult firstToday(int streakDays) => provisionalLessonResult(
          lesson: lesson,
          attempt: LessonAttempt(
            clientEventId: 'e3',
            lessonId: lesson.id,
            mistakes: 0,
            duration: Duration.zero,
            completedAt: DateTime.utc(2026, 11, 30),
          ),
          streakDays: streakDays,
          heartsBefore: 5,
          practisedToday: false,
        );
        expect(
          (firstToday(3).streakDays, firstToday(3).streakExtended),
          (4, true),
        );
        expect(firstToday(0).streakDays, 1);
      },
    );

    test('offline, a starter lesson completes with a provisional result, is queued '
        'and opens the next lesson', () async {
      final hive = TestHive.instance;
      await seedOfflineCache(hive, FixtureBundle(), media);
      final first = media.lessonIds.first;
      final c = ProviderContainer(
        overrides: [...mockApiOverrides(simulation: MockApiSimulation.offline)],
        retry: (_, _) => null,
      );
      addTearDown(c.dispose);
      c
          .read(lessonAttemptsProvider.notifier)
          .record(
            LessonAttempt(
              clientEventId: 'offline-attempt',
              lessonId: first,
              mistakes: 0,
              duration: const Duration(seconds: 60),
              completedAt: DateTime.now().toUtc(),
            ),
          );
      c.listen(lessonResultProvider(first), (_, _) {});

      final result = await c.read(lessonResultProvider(first).future);

      expect(result.xpEarned, 15);
      expect(result.newSignCount, 4);
      expect(hive.syncQueue.keys, ['offline-attempt']);
      final stops = PathLocalDataSource(hive)
          .readPath()!
          .value
          .units
          .first
          .stops;
      expect(stops.first.state, 'completed');
      expect(stops[1].state, 'current');
    });
  });

  testWidgets('SignAnimation falls back to the bundled media without a URL', (
    tester,
  ) async {
    await pumpThemed(
      tester,
      SignAnimation(
        url: null,
        asset: media.animationAsset('a'),
        label: 'Animation of the sign for a',
        size: 120,
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/offline_media/a/animation.webp',
    );
  });
}
