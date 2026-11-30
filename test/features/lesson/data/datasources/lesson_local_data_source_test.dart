import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/lesson/data/datasources/lesson_local_data_source.dart';
import 'package:ishara_app/features/lesson/data/models/lesson_dto.dart';

import '../../../../helpers/mock_api.dart';
import '../../../../helpers/test_hive.dart';

void main() {
  late LessonLocalDataSource local;
  setUp(() => local = LessonLocalDataSource(TestHive.instance));

  test('lessons round-trip under lesson.<id>', () async {
    final dto = LessonDto.fromJson(fixtureData('lessons/get_200'));
    expect(local.readLesson(FixtureIds.currentLesson), isNull);

    await local.writeLesson(FixtureIds.currentLesson, dto);

    expect(
      TestHive.instance.cache.containsKey('lesson.${FixtureIds.currentLesson}'),
      isTrue,
    );
    expect(local.readLesson(FixtureIds.currentLesson)!.value, dto);
  });

  test('no signed media URL is cached with a lesson', () async {
    final dto = LessonDto.fromJson(fixtureData('lessons/get_200'));
    final withUrls = dto.copyWith(
      signs: [
        for (final s in dto.signs)
          s.copyWith(
            animationUrl: 'https://cdn.test/${s.slug}.webp?token=secret',
            posterUrl: 'https://cdn.test/${s.slug}-poster.webp?token=secret',
            videoUrl: 'https://cdn.test/${s.slug}.mp4?token=secret',
          ),
      ],
    );
    await local.writeLesson(FixtureIds.currentLesson, withUrls);
    final raw = TestHive.instance.cache.get(
      'lesson.${FixtureIds.currentLesson}',
    )!;
    expect(raw['value'] as String, isNot(contains('http')));
    final cached = local.readLesson(FixtureIds.currentLesson)!.value;
    expect(cached.signs, hasLength(dto.signs.length));
    expect(cached.signs.every((s) => s.animationUrl == null), isTrue);
  });
}
