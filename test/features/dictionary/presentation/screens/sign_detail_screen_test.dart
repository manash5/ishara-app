import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/router/app_routes.dart';
import 'package:ishara_app/core/services/api/mock_api_settings.dart';
import 'package:ishara_app/core/theme/theme.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/dictionary/data/datasources/sign_local_data_source.dart';
import 'package:ishara_app/features/dictionary/data/models/sign_dto.dart';
import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';
import 'package:ishara_app/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:ishara_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:ishara_app/features/dictionary/presentation/providers/signer_video_provider.dart';
import 'package:ishara_app/features/dictionary/presentation/screens/dictionary_screen.dart';
import 'package:ishara_app/features/dictionary/presentation/screens/sign_detail_screen.dart';
import 'package:ishara_app/features/dictionary/presentation/widgets/sign_detail_sections.dart';
import 'package:ishara_app/features/practice/presentation/screens/practice_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/mock_api.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_themed.dart';
import '../../../../helpers/sign_builder.dart';
import '../../../../helpers/test_hive.dart';

const _video = 'https://cdn.test/signs/ka/video-0267eeed58.mp4?token=t';
const _animation =
    'https://cdn.test/signs/ka/animation-0a63fe3693.webp?token=t';

/// A fake for the video plugin: shows what it was asked to play.
Widget _fakeVideo(
  String url, {
  required bool slowMotion,
  required int replays,
}) => Text('video $url slow=$slowMotion replays=$replays');

Future<void> _pump(
  WidgetTester tester, {
  String slug = FixtureIds.kaSlug,
  ThemeMode mode = ThemeMode.light,
  List<Override> overrides = const [],
  MockApiSimulation? simulation,
  bool leftHanded = false,
  Sign? sign,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await pumpThemed(
    tester,
    ProviderScope(
      overrides: [
        ...mockApiOverrides(simulation: simulation),
        mirrorSignsProvider.overrideWithValue(leftHanded),
        signerVideoBuilderProvider.overrideWithValue(_fakeVideo),
        if (sign != null)
          signDetailProvider(slug).overrideWithValue(AsyncData(sign)),
        ...overrides,
      ],
      child: SignDetailScreen(slug: slug),
    ),
    mode: mode,
  );
  // Let the mock API answer and errors propagate.
  await pumpApi(tester);
  await tester.pump();
}

/// "ka" with every media URL and the NSL23 credit.
Sign _kaWithMedia({
  SignVerification verification = SignVerification.placeholder,
  String? videoUrl = _video,
  String? animationUrl = _animation,
}) => testSign(
  verification: verification,
  attribution: 'NSL23 dataset – Sunuwar, Borah & Kharga (2024), CC BY 4.0',
  animationUrl: animationUrl,
  videoUrl: videoUrl,
);

void main() {
  group('data', () {
    for (final mode in themeModes) {
      testWidgets('renders animation, title, chips, how-to and CTA ($mode)', (
        tester,
      ) async {
        await _pump(tester, mode: mode);
        final c = tokensFor(mode);

        // App bar title + headline.
        expect(find.text('क  ka'), findsWidgets);
        final animation = tester.widget<SignAnimation>(
          find.byType(SignAnimation),
        );
        expect(animation.label, contains('ka'));
        expect(find.widgetWithText(IsharaChip, 'Consonants'), findsOneWidget);
        expect(
          find.widgetWithText(IsharaChip, unverifiedChipLabel),
          findsOneWidget,
        );
        expect(find.text('How to sign'), findsOneWidget);
        expect(find.text('Practise this sign'), findsOneWidget);
        expect(find.byTooltip('Back'), findsOneWidget);
        // The fixtures have no video: no real-signer button.
        expect(find.text('Watch real signer'), findsNothing);

        expect(textColor(tester, 'How to sign'), c.textPrimary);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a letter shows its big glyph, meaning and the NSL23 credit', (
      tester,
    ) async {
      await _pump(tester, slug: 'ka');

      expect(find.text('क  ka'), findsOneWidget); // app bar
      final glyph = tester.widget<Text>(find.text('क'));
      expect(glyph.style?.fontFamily, 'AnekDevanagari');
      expect(find.text('ka'), findsOneWidget); // headline
      expect(find.widgetWithText(IsharaChip, 'Consonants'), findsOneWidget);
      expect(find.textContaining('NSL23 dataset'), findsOneWidget);
      // The credit is the last thing in the scroll body.
      expect(
        tester.getTopLeft(find.textContaining('NSL23 dataset')).dy,
        greaterThan(tester.getTopLeft(find.text('How to sign')).dy),
      );
    });

    for (final mode in themeModes) {
      testWidgets('a letter with media ($mode)', (tester) async {
        await _pump(tester, slug: 'ka', mode: mode, sign: _kaWithMedia());
        expect(
          tester.widget<SignAnimation>(find.byType(SignAnimation)).url,
          _animation,
        );
        expect(find.text('Watch real signer'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('unverified text is shown as a marked placeholder', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.text(signTextPendingVerification), findsOneWidget);
      expect(find.text(signStepsPendingVerification), findsOneWidget);
    });

    testWidgets('a verified sign has no Unverified chip', (tester) async {
      await _pump(
        tester,
        slug: 'ka',
        sign: _kaWithMedia(verification: SignVerification.checkedAgainstNdfn),
      );
      expect(find.text(unverifiedChipLabel), findsNothing);
      expect(find.widgetWithText(IsharaChip, 'Consonants'), findsOneWidget);
    });

    testWidgets('a null animationUrl shows the placeholder', (tester) async {
      await _pump(tester, slug: 'ka', sign: _kaWithMedia(animationUrl: null));
      final animation = tester.widget<SignAnimation>(
        find.byType(SignAnimation),
      );
      expect(animation.url, isNull);
      expect(find.byIcon(IsharaIcons.hand), findsWidgets);
    });

    testWidgets('numbered steps render when provided', (tester) async {
      await _pump(
        tester,
        sign: testSign().copyWith(howTo: 'Test step one\nTest step two'),
      );
      expect(find.text('Test step one'), findsOneWidget);
      expect(find.text('Test step two'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text(signStepsPendingVerification), findsNothing);
    });

    testWidgets('fits at 1.3x text scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(tester, slug: 'ka', sign: _kaWithMedia());
      expect(tester.takeException(), isNull);
    });
  });

  group('real signer video', () {
    testWidgets('toggles between the animation and the muted video', (
      tester,
    ) async {
      await _pump(tester, slug: 'ka', sign: _kaWithMedia());

      await tester.tap(find.text('Watch real signer'));
      await tester.pump();
      expect(find.byType(SignVideoPlayer), findsOneWidget);
      expect(find.text('video $_video slow=false replays=0'), findsOneWidget);
      expect(find.byType(SignAnimation), findsNothing);

      await tester.tap(find.text('Show animation'));
      await tester.pump();
      expect(find.byType(SignAnimation), findsOneWidget);
      expect(find.byType(SignVideoPlayer), findsNothing);
    });

    testWidgets('slow motion, replay and mirror reach the player', (
      tester,
    ) async {
      await _pump(tester, slug: 'ka', sign: _kaWithMedia());
      await tester.tap(find.text('Watch real signer'));
      await tester.pump();

      await tester.tap(find.bySemanticsLabel('Slow motion'));
      await tester.pump();
      expect(find.text('video $_video slow=true replays=0'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Replay'));
      await tester.pump();
      expect(find.text('video $_video slow=true replays=1'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Mirror video'));
      await tester.pump();
      final player = tester.widget<SignVideoPlayer>(
        find.byType(SignVideoPlayer),
      );
      expect(player.mirrored, isTrue);
      expect(player.slowMotion, isTrue);
    });

    testWidgets('hidden when the sign has no video', (tester) async {
      await _pump(tester, slug: 'ka', sign: _kaWithMedia(videoUrl: null));
      expect(find.text('Watch real signer'), findsNothing);
    });
  });

  group('left-handed learner', () {
    testWidgets('the animation is mirrored', (tester) async {
      await _pump(tester, slug: 'ka', sign: _kaWithMedia(), leftHanded: true);
      final animation = tester.widget<SignAnimation>(
        find.byType(SignAnimation),
      );
      expect(animation.mirror, isTrue);
      final flip = tester.widget<Transform>(
        find.descendant(
          of: find.byType(SignAnimation),
          matching: find.byType(Transform),
        ),
      );
      expect(flip.transform.storage.first, -1);
    });

    testWidgets('the real signer video starts mirrored', (tester) async {
      await _pump(tester, slug: 'ka', sign: _kaWithMedia(), leftHanded: true);
      await tester.tap(find.text('Watch real signer'));
      await tester.pump();
      expect(
        tester.widget<SignVideoPlayer>(find.byType(SignVideoPlayer)).mirrored,
        isTrue,
      );
    });

    testWidgets('a right-handed learner sees it unmirrored', (tester) async {
      await _pump(tester, slug: 'ka', sign: _kaWithMedia());
      expect(
        tester.widget<SignAnimation>(find.byType(SignAnimation)).mirror,
        isFalse,
      );
    });
  });

  group('states', () {
    testWidgets('loading', (tester) async {
      final pending = Completer<Sign?>();
      await _pump(
        tester,
        overrides: [
          signDetailProvider(FixtureIds.kaSlug)
              .overrideWith((_) => Stream.fromFuture(pending.future)),
        ],
      );
      expect(find.bySemanticsLabel('Loading sign'), findsOneWidget);
      expect(find.text('Practise this sign'), findsNothing);
    });

    testWidgets('error', (tester) async {
      await _pump(tester, simulation: MockApiSimulation.serverError);
      expect(find.text('Couldn’t load this sign'), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('unknown sign', (tester) async {
      await _pump(tester, slug: 'nope');
      expect(find.text('Sign not found'), findsOneWidget);
    });

    testWidgets('offline: the cached text, no video button', (tester) async {
      await SignLocalDataSource(TestHive.instance).writeSigns([
        for (final page in ['signs/list_page1', 'signs/list_page2'])
          for (final s in fixtureData<List<dynamic>>(page))
            SignDto.fromJson(s as Map<String, dynamic>),
      ]);
      await SignLocalDataSource(TestHive.instance).writeLearned({'ri'});
      await _pump(tester, slug: 'ri', simulation: MockApiSimulation.offline);
      expect(find.textContaining('ऋ'), findsWidgets);
      expect(find.text('Couldn’t load this sign'), findsNothing);
      // The cache never keeps signed URLs.
      expect(find.text('Watch real signer'), findsNothing);
      expect(
        tester.widget<SignAnimation>(find.byType(SignAnimation)).url,
        isNull,
      );
    });

    testWidgets('offline with nothing cached shows the error', (tester) async {
      await _pump(tester, simulation: MockApiSimulation.offline);
      expect(find.text('Couldn’t load this sign'), findsOneWidget);
    });
  });

  group('navigation', () {
    testWidgets('back returns to the dictionary', (tester) async {
      await pumpApp(
        tester,
        loggedIn: true,
        onboardingDone: true,
        location: const DictionaryRoute().location,
      );
      await tester.tap(find.text('अ'));
      await tester.pumpAndSettle();
      expect(find.byType(SignDetailScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(SignDetailScreen), findsNothing);
      expect(find.byType(DictionaryScreen), findsOneWidget);
    });

    testWidgets('practise opens Practice full-screen', (tester) async {
      await pumpApp(
        tester,
        loggedIn: true,
        onboardingDone: true,
        location: const SignDetailRoute(slug: FixtureIds.kaSlug).location,
      );
      expect(find.byType(IsharaBottomBar), findsOneWidget);
      await tester.tap(find.text('Practise this sign'));
      await tester.pumpAndSettle();
      expect(find.byType(PracticeScreen), findsOneWidget);
    });
  });

  group('locked', () {
    testWidgets('a sign no finished lesson taught shows how to unlock it', (
      tester,
    ) async {
      // me/learned_signs_200 doesn't list "i".
      await _pump(
        tester,
        slug: 'i',
        sign: testSign(slug: 'i'),
      );

      expect(find.text('Sign locked'), findsOneWidget);
      expect(find.text(lockedSignMessage), findsOneWidget);
      expect(find.text('Go to lessons'), findsOneWidget);
      expect(find.byType(SignAnimation), findsNothing);
    });

    testWidgets('a failed learned list offers a retry, not the sign', (
      tester,
    ) async {
      await _pump(
        tester,
        sign: testSign(),
        overrides: [
          learnedSignSlugsProvider.overrideWith(
            (ref) => Stream<Set<String>>.error(Exception('offline')),
          ),
        ],
      );

      expect(find.text('Couldn’t check your progress'), findsOneWidget);
      expect(find.byType(SignAnimation), findsNothing);
    });
  });
}
