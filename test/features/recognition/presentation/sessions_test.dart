import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/recognition/data/fake/recognition_fixtures.dart';
import 'package:ishara_app/features/recognition/data/recognition_providers.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';
import 'package:ishara_app/features/recognition/presentation/providers/fingerspell_session.dart';

import '../../../helpers/mock_api.dart';

void main() {
  ProviderContainer container(FakeCameraScenario scenario) {
    final c = ProviderContainer(overrides: mockApiOverrides());
    addTearDown(c.dispose);
    c.read(fakeCameraSettingsProvider.notifier).set(scenario);
    return c;
  }

  group('FingerspellSession', () {
    final word = FingerspellSession.keyFor(RecognitionFixtures.word);

    testWidgets('correct: advances क → म → ल, then correct', (tester) async {
      final c = container(FakeCameraScenario.correct);
      final provider = fingerspellSessionProvider(word);
      final indexes = <int>{};
      c.listen(provider, (_, next) => indexes.add(next.letterIndex));
      await tester.pump(const Duration(seconds: 5));
      expect(indexes, containsAll([0, 1, 2]));
      expect(c.read(provider).outcome, RecognitionOutcome.correct);
    });

    testWidgets('another letter held first → almost, naming it', (
      tester,
    ) async {
      final c = container(FakeCameraScenario.almost);
      final provider = fingerspellSessionProvider(word);
      c.listen(provider, (_, _) {});
      await tester.pump(const Duration(seconds: 3));
      final state = c.read(provider);
      expect(state.outcome, RecognitionOutcome.almost);
      expect(state.wrongLetter, isNot(RecognitionFixtures.word.first));
      expect(state.letterIndex, 0);
    });

    testWidgets('practice (no word) shows each accepted letter', (
      tester,
    ) async {
      final c = container(FakeCameraScenario.correct);
      final provider = fingerspellSessionProvider('');
      final accepted = <String>{};
      c.listen(provider, (_, next) {
        if (next.accepted case final a?) accepted.add(a);
      });
      await tester.pump(const Duration(seconds: 6));
      expect(accepted.length, greaterThanOrEqualTo(3));
      expect(c.read(provider).outcome, isNull);
    });
  });
}
