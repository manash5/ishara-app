import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/lesson/domain/balloon_pop_game.dart';

const _letters = [
  BalloonLetter(slug: 'a', glyph: 'अ'),
  BalloonLetter(slug: 'ka', glyph: 'क'),
  BalloonLetter(slug: 'i', glyph: 'इ'),
  BalloonLetter(slug: 'ma', glyph: 'म'),
  BalloonLetter(slug: 'u', glyph: 'उ', isMotion: true),
];

BalloonPopGame _game({int passPops = 3, int maxEscapes = 3}) => BalloonPopGame(
  letters: _letters,
  passPops: passPops,
  maxEscapes: maxEscapes,
  random: math.Random(1),
);

const _frame = Duration(milliseconds: 100);

/// Runs [game] for [d] in 100 ms ticks.
void _run(BalloonPopGame game, Duration d) {
  for (var t = Duration.zero; t < d; t += _frame) {
    game.tick(_frame);
  }
}

void main() {
  test('a 3 s countdown, then the first balloon rises from below', () {
    final game = _game();
    _run(game, const Duration(milliseconds: 2900));
    expect(game.phase, BalloonPopPhase.countdown);
    expect(game.countdownSeconds, 1);
    expect(game.balloons, isEmpty);
    expect(game.pop('a'), isNull, reason: 'no popping during the countdown');

    _run(game, const Duration(milliseconds: 200));
    expect(game.phase, BalloonPopPhase.playing);
    expect(game.balloons, hasLength(1));
    expect(game.balloons.single.y, lessThan(1 + BalloonPopGame.edge));
    expect(game.timeLeft, lessThan(const Duration(seconds: 60)));
  });

  test('at most 4 balloons float, each with a different letter', () {
    final game = _game();
    _run(game, const Duration(seconds: 9));
    final floating = game.balloons.where((b) => !b.popped).toList();
    expect(floating.length, lessThanOrEqualTo(4));
    expect(
      floating.map((b) => b.letter.slug).toSet(),
      hasLength(floating.length),
    );
    expect(floating.map((b) => b.x).toSet(), hasLength(floating.length));
  });

  test('movement letters rise more slowly', () {
    final game = _game();
    _run(game, const Duration(seconds: 9));
    for (final b in game.balloons) {
      expect(
        b.speed,
        closeTo(
          (1 + 2 * BalloonPopGame.edge) /
              (b.letter.isMotion ? game.motionRiseSeconds : game.riseSeconds),
          1e-9,
        ),
      );
    }
  });

  test(
    'a pop scores 10 × combo (up to ×5); an unknown letter pops nothing',
    () {
      final game = _game(passPops: 100);
      _run(game, const Duration(seconds: 3));
      expect(game.pop('nope'), isNull);
      var expected = 0;
      for (var i = 0; i < 7; i++) {
        final slug = game.visibleSlugs.first;
        final multiplier = math.min(i + 1, BalloonPopGame.maxMultiplier);
        expect(game.multiplier, multiplier);
        final popped = game.pop(slug);
        expect(popped, isNotNull);
        expect(popped!.popped, isTrue);
        expected += BalloonPopGame.pointsPerPop * multiplier;
        expect(game.score, expected);
        _run(game, const Duration(milliseconds: 1600)); // the next balloon
      }
      expect(game.pops, 7);
      expect(game.combo, 7);
      expect(game.bestCombo, 7);
    },
  );

  test('the lowest balloon with the letter pops; it bursts, then goes', () {
    final game = _game();
    _run(game, const Duration(seconds: 3));
    final slug = game.visibleSlugs.single;
    final b = game.pop(slug)!;
    expect(game.visibleSlugs, isNot(contains(slug)));
    expect(game.balloons, contains(b)); // bursting
    _run(game, const Duration(milliseconds: 400));
    expect(game.balloons, isNot(contains(b)));
  });

  test('an escape resets the combo; 3 escapes end the round', () {
    final game = _game();
    _run(game, const Duration(seconds: 3));
    game.pop(game.visibleSlugs.single);
    expect(game.combo, 1);
    // Nobody signs: balloons reach the top and escape.
    _run(game, const Duration(seconds: 12));
    expect(game.escapes, greaterThan(0));
    expect(game.combo, 0);
    _run(game, const Duration(seconds: 20));
    expect(game.escapes, 3);
    expect(game.phase, BalloonPopPhase.over);
    expect(game.passed, isFalse);
    expect(game.timeLeft, greaterThan(Duration.zero));

    // Over: time stops and nothing pops.
    final left = game.timeLeft;
    game.tick(const Duration(seconds: 1));
    expect(game.timeLeft, left);
    expect(game.pop('a'), isNull);
  });

  test('the round ends when time runs out; enough pops pass', () {
    final game = _game(maxEscapes: 1000);
    _run(game, const Duration(seconds: 3));
    while (game.phase == BalloonPopPhase.playing) {
      for (final slug in game.visibleSlugs.toList()) {
        if (game.pops < 3) game.pop(slug);
      }
      game.tick(_frame);
    }
    expect(game.timeLeft, Duration.zero);
    expect(game.pops, 3);
    expect(game.passed, isTrue);
  });
}
