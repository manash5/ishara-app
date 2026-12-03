import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/config/game_rules.dart';
import 'package:ishara_app/features/recognition/domain/letter_classifier.dart';
import 'package:ishara_app/features/recognition/domain/letter_matcher.dart';
import 'package:ishara_app/features/recognition/domain/probability_smoother.dart';

void main() {
  const labels = [
    ClassLabel('ka', 'क'),
    ClassLabel('kha', 'ख'),
    ClassLabel('_other', null),
  ];
  const config = ClassifierConfig(threshold: 0.85, window: 4);
  const frame = Duration(milliseconds: 33);

  Float32List p(double ka, double kha, double other) =>
      Float32List.fromList([ka, kha, other]);

  LetterMatcher matcher() =>
      LetterMatcher(labels: labels, config: config, target: 'ka');

  /// Feeds [n] identical frames from [start]; returns the last update.
  MatchUpdate feed(
    LetterMatcher m,
    Float32List? probs,
    int n, {
    Duration start = Duration.zero,
  }) {
    late MatchUpdate last;
    for (var i = 0; i < n; i++) {
      last = m.add(probs, start + frame * i);
    }
    return last;
  }

  group('ProbabilitySmoother', () {
    test('averages the last N vectors and resets', () {
      final s = ProbabilitySmoother(2);
      expect(s.add(p(1, 0, 0)), [1, 0, 0]);
      expect(s.add(p(0, 1, 0)), [0.5, 0.5, 0]);
      expect(s.add(p(0, 1, 0)), [0, 1, 0]); // the first one fell out
      s.reset();
      expect(s.length, 0);
      expect(s.add(p(0, 0, 1)), [0, 0, 1]);
    });
  });

  group('LetterMatcher', () {
    test('no hand', () {
      expect(matcher().add(null, Duration.zero).state, isA<NoHandState>());
    });

    test('leaders: the 3 most likely classes, most likely first', () {
      final u = feed(matcher(), p(0.2, 0.5, 0.3), 2);
      expect([for (final (l, _) in u.leaders) l.key], ['kha', '_other', 'ka']);
      expect(u.leaders.first.$2, closeTo(0.5, 1e-6));
      expect(matcher().add(null, Duration.zero).leaders, isEmpty);
    });

    test('tracking: a hand that is not the target, score = target probability x 100', () {
      final u = feed(matcher(), p(0.1, 0.2, 0.7), 3);
      expect(u.state, isA<TrackingState>());
      expect(u.state.score, closeTo(10, 1e-4));
      expect(u.top?.key, '_other');
    });

    test('almost: the target leads below the threshold, or its score reaches the almost level', () {
      expect(feed(matcher(), p(0.6, 0.3, 0.1), 3).state, isA<AlmostState>());
      final m = matcher();
      expect(
        feed(m, p(0.5, 0.0, 0.5), 3).state,
        isA<AlmostState>(),
      ); // tie, score = almost level
      expect(GameRules.fingerspellAlmostScore, 0.5);
    });

    test('matched only after the target stays above the threshold for the hold time', () {
      final m = matcher();
      final holdFrames =
          GameRules.fingerspellHold.inMicroseconds ~/ frame.inMicroseconds;
      expect(
        feed(m, p(0.95, 0.03, 0.02), holdFrames).state,
        isA<AlmostState>(),
      );
      final u = m.add(p(0.95, 0.03, 0.02), frame * (holdFrames + 1));
      expect(u.state, isA<MatchedState>());
      expect(u.state.score, closeTo(95, 1e-3));
    });

    test('threshold edge: exactly at the threshold counts, just below never matches', () {
      final at = matcher();
      expect(feed(at, p(0.85, 0.10, 0.05), 40).state, isA<MatchedState>());
      final below = matcher();
      expect(feed(below, p(0.849, 0.10, 0.051), 40).state, isA<AlmostState>());
    });

    test('a break in the hold starts the 0.5 s again', () {
      final m = matcher();
      feed(m, p(0.95, 0.03, 0.02), 10);
      // Two frames well below the threshold pull the mean down (window 4).
      feed(m, p(0.1, 0.8, 0.1), 2, start: frame * 10);
      final u = feed(m, p(0.95, 0.03, 0.02), 10, start: frame * 12);
      expect(u.state, isA<AlmostState>());
    });

    test('losing the hand resets the smoothing and the hold', () {
      final m = matcher();
      feed(m, p(0.95, 0.03, 0.02), 10);
      expect(m.add(null, frame * 10).state, isA<NoHandState>());
      expect(m.add(p(0.95, 0.03, 0.02), frame * 11).state, isA<AlmostState>());
    });

    test('matched stays until reset; a new target starts afresh', () {
      final m = matcher();
      feed(m, p(0.95, 0.03, 0.02), 30);
      expect(m.add(p(0.0, 0.0, 1.0), frame * 30).state, isA<MatchedState>());
      expect(m.add(null, frame * 31).state, isA<MatchedState>());
      m.reset();
      expect(m.add(null, frame * 32).state, isA<NoHandState>());
      m.target = 'kha';
      expect(feed(m, p(0.03, 0.95, 0.02), 30).state, isA<MatchedState>());
    });

    test('a different letter held above the threshold is reported once', () {
      final m = matcher();
      final reports = <String>[];
      for (var i = 0; i < 40; i++) {
        final u = m.add(p(0.02, 0.95, 0.03), frame * i);
        expect(u.state, isA<TrackingState>());
        if (u.heldOther != null) reports.add(u.heldOther!.key);
      }
      expect(reports, ['kha']);
    });

    test('rejects an unknown target and a wrong-length vector', () {
      expect(
        () => LetterMatcher(labels: labels, config: config, target: 'zz'),
        throwsArgumentError,
      );
      expect(
        () => matcher().add(Float32List(2), Duration.zero),
        throwsArgumentError,
      );
    });
  });
}
