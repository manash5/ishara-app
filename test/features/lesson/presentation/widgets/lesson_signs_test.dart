import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/dictionary/data/models/sign_dto.dart';
import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';
import 'package:ishara_app/features/lesson/presentation/providers/lesson_models.dart';
import 'package:ishara_app/features/lesson/presentation/widgets/lesson_signs.dart';
import 'package:ishara_app/features/lesson/presentation/widgets/match_pairs_exercise_view.dart';
import 'package:ishara_app/features/lesson/presentation/widgets/pick_sign_exercise_view.dart';
import 'package:ishara_app/features/lesson/presentation/widgets/recognise_exercise_view.dart';
import 'package:ishara_app/features/lesson/presentation/widgets/watch_exercise_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/mock_api.dart';
import '../lesson_test_utils.dart';

/// The fixture lesson's signs, each with an animation URL named after it.
List<Sign> _signs() => [
  for (final s
      in fixtureData<Map<String, dynamic>>('lessons/get_200')['signs'] as List)
    SignDto.fromJson(s as Map<String, dynamic>)
        .copyWith(animationUrl: 'https://cdn.test/${s['slug']}.webp?token=t')
        .toEntity(),
];

String _url(String slug) => 'https://cdn.test/$slug.webp?token=t';

Future<void> _pump(
  WidgetTester tester,
  Widget view, {
  bool mirror = false,
  List<Sign>? signs,
}) => pumpExercise(
  tester,
  LessonSigns(signs: signs ?? _signs(), mirror: mirror, child: view),
);

List<SignAnimation> _animations(WidgetTester tester) =>
    tester.widgetList<SignAnimation>(find.byType(SignAnimation)).toList();

void main() {
  testWidgets('watch: the new sign plays as an animation in the player', (
    tester,
  ) async {
    final e = fakeExercise<WatchExercise>();
    await _pump(tester, WatchExerciseView(exercise: e));

    final player = tester.widget<SignVideoPlayer>(find.byType(SignVideoPlayer));
    expect(player.video, isA<SignAnimation>());
    expect((player.video! as SignAnimation).url, _url(e.signSlug!));
  });

  testWidgets(
    'recognise: the tested sign animates; its label hides the answer',
    (tester) async {
      final e = fakeExercise<RecogniseExercise>();
      await _pump(
        tester,
        RecogniseExerciseView(
          exercise: e,
          state: stateOn<RecogniseExercise>(),
          onSelect: (_) {},
        ),
      );

      final animation = _animations(tester).single;
      expect(animation.url, _url(e.signSlug!));
      expect(animation.label, isNot(contains(e.answer)));
    },
  );

  testWidgets('pick the sign: each option shows its own sign, in order', (
    tester,
  ) async {
    final e = fakeExercise<PickSignExercise>();
    await _pump(
      tester,
      PickSignExerciseView(
        exercise: e,
        state: stateOn<PickSignExercise>(),
        onSelect: (_) {},
      ),
    );

    final options = tester.widgetList<VideoOption>(find.byType(VideoOption));
    expect(
      [for (final o in options) (o.video! as SignAnimation).url],
      [for (final s in e.optionSlugs) _url(s)],
    );
    // The answer's video shows the tested sign.
    expect(e.optionSlugs[e.answerIndex], e.signSlug);
  });

  testWidgets('match pairs: video row r shows the sign of word videoOrder[r]', (
    tester,
  ) async {
    final e = fakeExercise<MatchPairsExercise>();
    await _pump(
      tester,
      MatchPairsExerciseView(
        exercise: e,
        state: stateOn<MatchPairsExercise>(),
        onTapWord: (_) {},
        onTapVideo: (_) {},
      ),
    );

    final options = tester.widgetList<VideoOption>(find.byType(VideoOption));
    expect(
      [for (final o in options) (o.video! as SignAnimation).url],
      [for (final w in e.videoOrder) _url(e.optionSlugs[w])],
    );
  });

  testWidgets(
    'a left-handed learner sees mirrored options and a mirrored player',
    (tester) async {
      await _pump(
        tester,
        PickSignExerciseView(
          exercise: fakeExercise<PickSignExercise>(),
          state: stateOn<PickSignExercise>(),
          onSelect: (_) {},
        ),
        mirror: true,
      );
      expect(_animations(tester).every((a) => a.mirror), isTrue);

      await _pump(
        tester,
        WatchExerciseView(exercise: fakeExercise<WatchExercise>()),
        mirror: true,
      );
      expect(
        tester.widget<SignVideoPlayer>(find.byType(SignVideoPlayer)).mirrored,
        isTrue,
      );
    },
  );

  testWidgets('without the sign media the frames keep their placeholder', (
    tester,
  ) async {
    await _pump(
      tester,
      WatchExerciseView(exercise: fakeExercise<WatchExercise>()),
      signs: const [],
    );
    expect(
      tester.widget<SignVideoPlayer>(find.byType(SignVideoPlayer)).video,
      isNull,
    );
  });
}
