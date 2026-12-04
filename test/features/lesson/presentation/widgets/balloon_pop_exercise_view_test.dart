import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/config/game_rules.dart';
import 'package:ishara_app/core/router/app_routes.dart';
import 'package:ishara_app/core/services/api/mock_api_adapter.dart';
import 'package:ishara_app/core/theme/theme.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/lesson/data/models/lesson_dto.dart';
import 'package:ishara_app/features/lesson/domain/entities/exercise.dart';
import 'package:ishara_app/features/lesson/presentation/providers/lesson_player_provider.dart';
import 'package:ishara_app/features/lesson/presentation/widgets/balloon_pop_exercise_view.dart';
import 'package:ishara_app/features/lesson/presentation/widgets/recognise_exercise_view.dart';
import 'package:ishara_app/features/recognition/data/recognition_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/mock_api.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  const id = MockApiAdapter.checkpointLessonId;

  test('lessons/get_checkpoint_200 maps to a Balloon Pop exercise', () {
    final lesson = LessonDto.fromJson(fixtureData('lessons/get_checkpoint_200'))
        .toEntity();
    final game = lesson.exercises.single as BalloonPopExercise;
    expect(game.letters.map((l) => l.slug), ['a', 'ka', 'i', 'ma', 'u', 'la']);
    expect(game.letters.firstWhere((l) => l.slug == 'u').isMotion, isTrue);
    expect(game.letters.firstWhere((l) => l.slug == 'ka').isMotion, isFalse);
    expect(game.duration, const Duration(seconds: 60));
    expect((game.maxEscapes, game.passPops), (3, 8));
    expect(game.fallback.answer, 'क  ka');
    expect(game.isCamera, isTrue);
    expect(lesson.summary?.kind.name, 'checkpoint');
  });

  /// Opens the checkpoint without settling: the game's ticker keeps
  /// frames coming, so settling would play the whole round.
  Future<ProviderContainer> pumpGame(
    WidgetTester tester, {
    FakeCameraScenario camera = FakeCameraScenario.correct,
  }) async {
    final c = await pumpApp(
      tester,
      loggedIn: true,
      onboardingDone: true,
      settle: false,
      location: const LessonRoute(lessonId: id).location,
      overrides: [
        fakeCameraSettingsProvider.overrideWithBuild((ref, _) => camera),
      ],
    );
    await pumpApi(tester);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return c;
  }

  /// Plays [d] of game time in 100 ms frames.
  Future<void> play(WidgetTester tester, Duration d) async {
    for (var t = Duration.zero; t < d; t += const Duration(milliseconds: 100)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  int heartsShown(WidgetTester tester) => tester
      .widget<LessonProgressHeader>(find.byType(LessonProgressHeader))
      .hearts;

  testWidgets('counts down, then balloons with letters rise over the camera', (
    tester,
  ) async {
    await pumpGame(tester, camera: FakeCameraScenario.noHand);
    expect(find.byType(BalloonPopExerciseView), findsOneWidget);
    expect(find.text('Pop the balloons'), findsOneWidget);
    expect(find.text('Show your hand in the frame'), findsOneWidget);
    // Camera screens use the dark theme.
    final context = tester.element(find.byType(BalloonPopExerciseView));
    expect(Theme.of(context).brightness, Brightness.dark);

    await play(tester, const Duration(milliseconds: 500));
    expect(find.byKey(const Key('balloon-countdown')), findsOneWidget);
    await play(tester, const Duration(seconds: 3));
    expect(find.byKey(const Key('balloon-countdown')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Balloon ')), findsWidgets);
    expect(find.text('0/8 popped · 0'), findsOneWidget);
  });

  testWidgets(
    'signing the balloon letters pops them and passes the checkpoint',
    (tester) async {
      await pumpGame(tester);
      // The fake camera signs the letters in turn; visible ones pop.
      await play(tester, const Duration(seconds: 64));
      expect(find.text('Nicely done!'), findsOneWidget);
      expect(find.text('Checkpoint passed — +3 XP'), findsOneWidget);
      expect(heartsShown(tester), GameRules.maxHearts);
    },
  );

  testWidgets('no pops: almost (no heart lost); Try again starts a new round', (
    tester,
  ) async {
    final c = await pumpGame(tester, camera: FakeCameraScenario.wrong);
    // Letters that aren't on balloons pop nothing; 3 balloons escape.
    await play(tester, const Duration(seconds: 40));
    expect(find.text('Almost there'), findsOneWidget);
    expect(
      find.text('Pop at least 8 balloons to pass. You’ve got this!'),
      findsOneWidget,
    );
    expect(heartsShown(tester), GameRules.maxHearts);
    expect(c.read(lessonPlayerProvider(id)).mistakes, 0);

    await tester.tap(find.text('Try again'));
    await play(tester, const Duration(seconds: 1));
    expect(find.byType(FeedbackSheet), findsNothing);
    expect(find.byKey(const Key('balloon-countdown')), findsOneWidget);
  });

  testWidgets("Can't use the camera now plays the recognise fallback", (
    tester,
  ) async {
    await pumpGame(tester, camera: FakeCameraScenario.noHand);
    await tester.tap(find.text('Can’t use the camera now'));
    await play(tester, const Duration(seconds: 1));
    expect(find.byType(BalloonPopExerciseView), findsNothing);
    expect(find.byType(RecogniseExerciseView), findsOneWidget);
    expect(find.text('क  ka'), findsWidgets);
  });
}
