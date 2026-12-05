import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/theme/theme.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:ishara_app/features/practice/presentation/screens/practice_screen.dart';
import 'package:ishara_app/features/recognition/data/recognition_providers.dart';
import 'package:ishara_app/features/recognition/domain/letter_matcher.dart';
import 'package:ishara_app/features/recognition/presentation/providers/camera_session_state.dart';
import 'package:ishara_app/features/recognition/presentation/providers/recognition_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/mock_api.dart';

/// A controller frozen in one state (no camera): for the feedback states.
class _Fixed extends RecognitionController {
  _Fixed(this.fixed);

  final LetterRecognitionState fixed;
  String? picked;
  int resets = 0;

  @override
  LetterRecognitionState build() => fixed;

  @override
  void setTarget(String slug) {
    picked = slug;
    state = LetterRecognitionState(
      target: slug,
      recognition: fixed.recognition,
      camera: fixed.camera,
      model: fixed.model,
    );
  }

  @override
  void reset() => resets++;
}

void main() {
  Future<void> pumpPractice(
    WidgetTester tester, {
    FakeCameraScenario camera = FakeCameraScenario.correct,
    LetterRecognitionState? fixed,
    double textScale = 1,
    Set<String>? learned,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...mockApiOverrides(),
          fakeCameraSettingsProvider.overrideWithBuild((ref, _) => camera),
          if (fixed != null)
            recognitionControllerProvider.overrideWith(() => _Fixed(fixed)),
          if (learned != null)
            learnedSignSlugsProvider.overrideWith(
              (ref) => Stream.value(learned),
            ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const PracticeScreen(),
        ),
      ),
    );
    await pumpApi(tester);
    // Lets the sign animation's image load finish (no pending timers).
    await tester.pump(const Duration(seconds: 1));
  }

  LetterRecognitionState ready(RecognitionState r, {String target = 'ka'}) =>
      LetterRecognitionState(
        target: target,
        recognition: r,
        camera: CameraStatus.ready,
        model: ModelStatus.ready,
      );

  String chip(WidgetTester tester) =>
      tester.widget<IsharaChip>(find.byKey(const Key('practice-state'))).label;

  String score(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('practice-score'))).data!;

  testWidgets('camera (dark) theme, works offline, closable', (tester) async {
    await pumpPractice(tester, camera: FakeCameraScenario.noHand);
    final context = tester.element(find.byType(CameraFeed));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(context.colors, IsharaColors.dark);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Works offline'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
  });

  testWidgets('offers only letters the model can check (classifier)', (
    tester,
  ) async {
    await pumpPractice(tester, camera: FakeCameraScenario.noHand);
    // Mock letters a, aa, ka, kha, ga, gha are "classifier"; the fake model
    // knows a, ka (and ma, la, i, u, which the mock API doesn't list).
    expect(find.byKey(const Key('practice-letter-a')), findsOneWidget);
    expect(find.byKey(const Key('practice-letter-ka')), findsOneWidget);
    expect(find.byKey(const Key('practice-letter-aa')), findsNothing);
    expect(find.byKey(const Key('practice-target-animation')), findsOneWidget);
  });

  testWidgets('offers only letters a finished lesson taught', (tester) async {
    // The fake model knows a and ka; only ka has been learned.
    await pumpPractice(
      tester,
      camera: FakeCameraScenario.noHand,
      learned: {'ka'},
    );
    expect(find.byKey(const Key('practice-letter-ka')), findsOneWidget);
    expect(find.byKey(const Key('practice-letter-a')), findsNothing);
  });

  testWidgets('nothing learned yet: says to finish a lesson first', (
    tester,
  ) async {
    await pumpPractice(
      tester,
      camera: FakeCameraScenario.noHand,
      learned: const {},
    );
    expect(find.text('No letters to practise yet'), findsOneWidget);
    expect(find.text('Go to lessons'), findsOneWidget);
    expect(find.byType(CameraFeed), findsNothing);
  });

  testWidgets('no hand: ghost pose, friendly chip, no score', (tester) async {
    await pumpPractice(tester, camera: FakeCameraScenario.noHand);
    await tester.pump(const Duration(seconds: 1));
    expect(chip(tester), 'Show your hand in the frame');
    final feed = tester.widget<CameraFeed>(find.byType(CameraFeed));
    expect(feed.overlay, HandOverlayStyle.ghost);
    expect(score(tester), '—');
    expect(find.bySemanticsLabel('Match score: no hand yet'), findsOneWidget);
  });

  testWidgets('tracking: hand detected and the match score', (tester) async {
    await pumpPractice(tester, fixed: ready(const TrackingState(20.4)));
    expect(chip(tester), 'Hand detected');
    expect(score(tester), '20');
    expect(find.bySemanticsLabel('Match score 20 out of 100'), findsOneWidget);
    expect(find.text('Matched!'), findsNothing);
  });

  testWidgets('almost: hold still', (tester) async {
    await pumpPractice(tester, fixed: ready(const AlmostState(78)));
    expect(chip(tester), 'Almost — hold still');
    expect(score(tester), '78');
  });

  testWidgets('matched: a clear success sheet with next / try again', (
    tester,
  ) async {
    await pumpPractice(tester, fixed: ready(const MatchedState(93)));
    expect(find.byKey(const Key('practice-matched')), findsOneWidget);
    expect(find.text('Matched!'), findsWidgets);
    expect(find.textContaining('Match score 93'), findsOneWidget);
    expect(find.textContaining('accuracy', findRichText: true), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.tap(find.text('Next letter'));
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PracticeScreen)),
    );
    final controller =
        container.read(recognitionControllerProvider.notifier) as _Fixed;
    expect(controller.resets, 1);
    expect(controller.picked, isNot('ka'));
  });

  testWidgets('tapping a letter picks it as the target', (tester) async {
    await pumpPractice(tester, fixed: ready(const TrackingState(5)));
    await tester.tap(find.byKey(const Key('practice-letter-a')));
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PracticeScreen)),
    );
    final controller =
        container.read(recognitionControllerProvider.notifier) as _Fixed;
    expect(controller.picked, 'a');
  });

  for (final (status, action) in const [
    (CameraStatus.permissionDenied, 'Allow camera'),
    (CameraStatus.permanentlyDenied, 'Open settings'),
    (CameraStatus.unavailable, 'Try again'),
  ]) {
    testWidgets('${status.name}: explains and offers "$action"', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        fixed: LetterRecognitionState(
          target: 'ka',
          camera: status,
          model: ModelStatus.ready,
        ),
      );
      expect(find.text(action), findsOneWidget);
      expect(find.byType(CameraFeed), findsNothing);
    });
  }

  testWidgets('with the fake camera the target letter gets matched', (
    tester,
  ) async {
    await pumpPractice(tester);
    // The synthetic hand cycles through its letters, holding each ~0.9 s;
    // the default target (अ, the first letter) comes round within a cycle.
    var matched = false;
    for (var i = 0; i < 100 && !matched; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      matched = find.byKey(const Key('practice-matched')).evaluate().isNotEmpty;
    }
    expect(matched, isTrue);
    final feed = tester.widget<CameraFeed>(find.byType(CameraFeed));
    expect(feed.landmarks, hasLength(21));
    expect(feed.mirror, isTrue);
  });

  testWidgets('lays out at 1.3x text scale', (tester) async {
    await pumpPractice(
      tester,
      fixed: ready(const MatchedState(90)),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });
}
