import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/router/app_routes.dart';
import 'package:ishara_app/core/services/api/mock_api_settings.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:ishara_app/features/dictionary/data/datasources/sign_local_data_source.dart';
import 'package:ishara_app/features/dictionary/data/models/sign_dto.dart';
import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';
import 'package:ishara_app/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:ishara_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:ishara_app/features/dictionary/presentation/screens/dictionary_screen.dart';
import 'package:ishara_app/features/dictionary/presentation/screens/sign_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/mock_api.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_themed.dart';
import '../../../../helpers/sign_builder.dart';
import '../../../../helpers/test_hive.dart';

/// The mock API serves 11 letters (vowels अ आ इ ई उ ऊ ऋ, then क ख ग घ); none
/// has media yet, so every poster is a placeholder.
Future<void> _pump(
  WidgetTester tester, {
  ThemeMode mode = ThemeMode.light,
  List<Override> overrides = const [],
  MockApiSimulation? simulation,
  bool leftHanded = false,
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
        ...overrides,
      ],
      child: const DictionaryScreen(),
    ),
    mode: mode,
  );
  // Let the mock API answer and errors propagate.
  await pumpApi(tester);
  await tester.pump();
}

Finder _tile(String title) =>
    find.widgetWithText(SignListTile, title, skipOffstage: false);

double _y(WidgetTester tester, Finder f) => tester.getTopLeft(f.first).dy;

void main() {
  group('data', () {
    for (final mode in themeModes) {
      testWidgets('renders the header, filters and grouped list ($mode)', (
        tester,
      ) async {
        await _pump(tester, mode: mode);
        final c = tokensFor(mode);

        expect(find.text('Dictionary'), findsOneWidget);
        // me/learned_signs_200 lists 6 of the 11 fixture signs.
        expect(find.text('6 of 11 signs learned'), findsOneWidget);
        expect(find.text('Search signs'), findsOneWidget);
        expect(find.text('All signs'), findsOneWidget);
        expect(find.text('A–Z'), findsOneWidget);
        expect(find.widgetWithText(IsharaChip, 'Greetings'), findsNothing);
        for (final chip in ['All', 'Vowels', 'Consonants']) {
          expect(find.widgetWithText(IsharaChip, chip), findsOneWidget);
        }
        expect(
          find.byType(SignListTile, skipOffstage: false),
          findsNWidgets(11),
        );
        expect(find.byType(HeroBackdrop), findsOneWidget);
        expect(find.byType(ContentPanel), findsOneWidget);

        expect(textColor(tester, 'Dictionary'), c.staticWhite);
        expect(textColor(tester, 'क'), c.textPrimary);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('letters sit under chart headings, in chart order', (
      tester,
    ) async {
      await _pump(tester);

      final headings = ['Vowels', 'क-वर्ग'];
      for (final h in headings) {
        expect(
          find.widgetWithText(SectionHeader, h, skipOffstage: false),
          findsOneWidget,
          reason: h,
        );
      }
      final ys = [
        for (final h in headings)
          _y(
            tester,
            find.widgetWithText(SectionHeader, h, skipOffstage: false),
          ),
      ];
      expect(ys, orderedEquals([...ys]..sort()));
      // Groups with no signs in the fixtures get no heading.
      expect(find.text('च-वर्ग', skipOffstage: false), findsNothing);

      // Each tile sits between its heading and the next one.
      double heading(String h) => _y(
        tester,
        find.widgetWithText(SectionHeader, h, skipOffstage: false),
      );
      expect(_y(tester, _tile('अ')), greaterThan(heading('Vowels')));
      expect(_y(tester, _tile('आ')), lessThan(heading('क-वर्ग')));
      expect(_y(tester, _tile('क')), greaterThan(heading('क-वर्ग')));
      expect(_y(tester, _tile('ऋ')), lessThan(heading('क-वर्ग')));
      expect(_y(tester, _tile('घ')), greaterThan(heading('क-वर्ग')));
    });

    testWidgets('a letter tile shows the glyph, its meaning and a poster', (
      tester,
    ) async {
      await _pump(tester);

      expect(
        find.descendant(of: _tile('क'), matching: find.text('ka')),
        findsOneWidget,
      );
      final poster = tester.widget<SignAnimation>(
        find.descendant(of: _tile('क'), matching: find.byType(SignAnimation)),
      );
      expect(poster.url, isNull); // the fixtures have no media: placeholder
      expect(poster.label, 'Poster of the sign for ka');
      expect(poster.mirror, isFalse);
    });

    testWidgets('a left-handed learner sees mirrored posters', (tester) async {
      await _pump(tester, leftHanded: true);

      final posters = tester.widgetList<SignAnimation>(
        find.byType(SignAnimation, skipOffstage: false),
      );
      expect(posters, isNotEmpty);
      expect(posters.every((p) => p.mirror), isTrue);
    });

    testWidgets('fits at 1.3x text scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(tester);
      expect(find.text('Vowels'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('search and filters', () {
    testWidgets('search narrows the list and its headings', (tester) async {
      await _pump(tester);
      await tester.enterText(find.byType(TextField), 'gha');
      await tester.pump();

      expect(_tile('घ'), findsOneWidget);
      expect(find.byType(SignListTile), findsOneWidget);
      expect(find.widgetWithText(SectionHeader, 'क-वर्ग'), findsOneWidget);
      expect(find.widgetWithText(SectionHeader, 'Vowels'), findsNothing);
    });

    testWidgets('search matches the Devanagari glyph', (tester) async {
      await _pump(tester);
      await tester.enterText(find.byType(TextField), 'ख');
      await tester.pump();

      expect(_tile('ख'), findsOneWidget);
      expect(find.byType(SignListTile), findsOneWidget);
    });

    testWidgets('no results offers to clear the search', (tester) async {
      await _pump(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();

      expect(find.text('No signs found'), findsOneWidget);
      expect(find.text('No signs match “zzz”.'), findsOneWidget);
      expect(find.byType(SignListTile), findsNothing);

      await tester.tap(find.text('Clear search'));
      await tester.pump();
      expect(_tile('क'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('category chip filters and is marked selected', (tester) async {
      await _pump(tester);
      await tester.tap(find.widgetWithText(IsharaChip, 'Consonants'));
      await tester.pump();

      expect(_tile('क'), findsOneWidget);
      expect(_tile('अ'), findsNothing);
      final chip = tester.widget<IsharaChip>(
        find.widgetWithText(IsharaChip, 'Consonants'),
      );
      expect(chip.selected, isTrue);

      await tester.tap(find.widgetWithText(IsharaChip, 'All'));
      await tester.pump();
      expect(_tile('अ'), findsOneWidget);
    });

    testWidgets('A–Z is one alphabetical list without headings', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.text('A–Z'));
      await tester.pump();

      expect(
        find.widgetWithText(SectionHeader, 'Vowels', skipOffstage: false),
        findsNothing,
      );
      // "a" < "gha" < "ka": by English meaning.
      expect(_y(tester, _tile('अ')), lessThan(_y(tester, _tile('घ'))));
      expect(_y(tester, _tile('घ')), lessThan(_y(tester, _tile('क'))));
    });
  });

  group('states', () {
    testWidgets('loading shows the skeleton', (tester) async {
      final pending = Completer<List<Sign>>();
      await _pump(
        tester,
        overrides: [
          signsProvider().overrideWith(
            (_) => Stream.fromFuture(pending.future),
          ),
        ],
      );
      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(find.text('Nepali Sign Language'), findsOneWidget);
    });

    testWidgets('error shows a message; Try again loads again', (tester) async {
      var loads = 0;
      await _pump(
        tester,
        overrides: [
          signsProvider().overrideWith((_) {
            loads++;
            return loads == 1
                ? Stream.error(Exception('offline'))
                : Stream.value([testSign()]);
          }),
        ],
      );
      expect(find.text('Couldn’t load signs'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.textContaining('offline'), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump();

      expect(loads, 2);
      expect(find.text('Couldn’t load signs'), findsNothing);
      expect(_tile('क'), findsOneWidget);
    });

    testWidgets('offline with nothing cached shows the error', (tester) async {
      await _pump(tester, simulation: MockApiSimulation.offline);
      expect(find.text('Couldn’t load signs'), findsOneWidget);
    });

    testWidgets('empty dictionary', (tester) async {
      await _pump(
        tester,
        overrides: [signsProvider().overrideWith((_) => Stream.value([]))],
      );
      expect(find.text('No signs yet'), findsOneWidget);
    });

    testWidgets('signs with posters pass the URL to the thumbnail', (
      tester,
    ) async {
      await _pump(
        tester,
        overrides: [
          signsProvider().overrideWith(
            (_) => Stream.value([
              testSign(
                posterUrl: 'https://cdn.test/signs/ka/poster-1.webp?t=x',
              ),
            ]),
          ),
        ],
      );
      final poster = tester.widget<SignAnimation>(find.byType(SignAnimation));
      expect(poster.url, 'https://cdn.test/signs/ka/poster-1.webp?t=x');
      expect(poster.size, 48);
    });
  });

  group('offline', () {
    testWidgets('shows the cached list and searches it locally', (
      tester,
    ) async {
      await SignLocalDataSource(TestHive.instance).writeSigns([
        for (final page in ['signs/list_page1', 'signs/list_page2'])
          for (final s in fixtureData<List<dynamic>>(page))
            SignDto.fromJson(s as Map<String, dynamic>),
      ]);
      await _pump(tester, simulation: MockApiSimulation.offline);

      expect(find.text('11 signs · Nepali Sign Language'), findsOneWidget);
      expect(find.byType(SignListTile, skipOffstage: false), findsNWidgets(11));
      expect(find.text('Couldn’t load signs'), findsNothing);

      await tester.enterText(find.byType(TextField), 'gha');
      await tester.pump();
      expect(find.byType(SignListTile), findsOneWidget);
      expect(_tile('घ'), findsOneWidget);
    });
  });

  testWidgets('tapping a sign opens its detail inside the shell', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      loggedIn: true,
      onboardingDone: true,
      location: const DictionaryRoute().location,
    );
    // The first row of the list (Vowels come first).
    await tester.tap(find.text('अ'));
    await tester.pumpAndSettle();

    expect(
      currentLocation(container),
      const SignDetailRoute(slug: 'a').location,
    );
    expect(find.byType(SignDetailScreen), findsOneWidget);
    expect(find.byType(IsharaBottomBar), findsOneWidget);
  });

  group('locked signs', () {
    testWidgets('signs no finished lesson taught are locked; learned ones '
        'are not', (tester) async {
      await _pump(tester);

      // me/learned_signs_200: अ आ क ख ग घ are learned; इ is not.
      expect(tester.widget<SignListTile>(_tile('अ')).locked, isFalse);
      expect(tester.widget<SignListTile>(_tile('क')).locked, isFalse);
      expect(tester.widget<SignListTile>(_tile('इ')).locked, isTrue);
    });

    testWidgets('tapping a locked sign explains how to unlock it and stays', (
      tester,
    ) async {
      final container = await pumpApp(
        tester,
        loggedIn: true,
        onboardingDone: true,
        location: const DictionaryRoute().location,
      );
      await tester.ensureVisible(find.text('इ'));
      await tester.tap(find.text('इ'));
      await tester.pump();

      expect(find.text(lockedSignMessage), findsOneWidget);
      expect(currentLocation(container), const DictionaryRoute().location);
    });

    testWidgets('until the learned list loads, every sign is locked', (
      tester,
    ) async {
      await _pump(
        tester,
        overrides: [
          learnedSignSlugsProvider.overrideWith(
            (ref) => Completer<Set<String>>().future.asStream(),
          ),
        ],
      );

      expect(tester.widget<SignListTile>(_tile('अ')).locked, isTrue);
      expect(find.text('11 signs · Nepali Sign Language'), findsOneWidget);
    });
  });
}
