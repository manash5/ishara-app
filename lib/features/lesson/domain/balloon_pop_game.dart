/// The Balloon Pop camera checkpoint (docs/game-rules.md → Camera
/// checkpoint): balloons carrying letters rise over the camera; signing a
/// visible letter pops it. Pure Dart; time only moves through [BalloonPopGame.tick].
library;

import 'dart:math' as math;

/// A letter a balloon can carry.
class BalloonLetter {
  const BalloonLetter({
    required this.slug,
    required this.glyph,
    this.isMotion = false,
  });

  final String slug;
  final String glyph;

  /// A movement letter (DTW): its balloon rises more slowly, since the sign
  /// takes longer (move, then hold).
  final bool isMotion;

  @override
  bool operator ==(Object other) =>
      other is BalloonLetter &&
      other.slug == slug &&
      other.glyph == glyph &&
      other.isMotion == isMotion;

  @override
  int get hashCode => Object.hash(slug, glyph, isMotion);
}

/// One balloon on screen. [x] is the lane centre (0–1 across); [y] is the
/// balloon centre (0 = top edge, 1 = bottom edge): it starts below the
/// screen and escapes above it.
class Balloon {
  Balloon({
    required this.id,
    required this.letter,
    required this.x,
    required this.y,
    required this.speed,
  });

  final int id;
  final BalloonLetter letter;
  final double x;
  double y;

  /// Screen heights per second.
  final double speed;

  /// Seconds since it was popped (null while floating).
  double? poppedFor;

  bool get popped => poppedFor != null;
}

enum BalloonPopPhase { countdown, playing, over }

/// The game state. Mutable: the view owns one per try and calls [tick] from
/// its ticker and [pop] when the learner signs a letter.
class BalloonPopGame {
  BalloonPopGame({
    required List<BalloonLetter> letters,
    this.duration = const Duration(seconds: 60),
    this.maxEscapes = 3,
    this.passPops = 8,
    this.countdown = const Duration(seconds: 3),
    this.maxOnScreen = 4,
    this.spawnEvery = const Duration(milliseconds: 1600),
    this.riseSeconds = 7,
    this.motionRiseSeconds = 11,
    math.Random? random,
  }) : assert(letters.isNotEmpty, 'a game needs letters'),
       letters = List.unmodifiable(letters),
       _random = random ?? math.Random(),
       _countdownLeft = countdown.inMicroseconds / 1e6,
       _timeLeft = duration.inMicroseconds / 1e6;

  final List<BalloonLetter> letters;
  final Duration duration;
  final int maxEscapes;
  final int passPops;
  final Duration countdown;
  final int maxOnScreen;
  final Duration spawnEvery;

  /// Seconds a balloon takes from the bottom to the top.
  final double riseSeconds;
  final double motionRiseSeconds;

  /// Points per pop, times the combo multiplier.
  static const pointsPerPop = 10;
  static const maxMultiplier = 5;

  /// Balloons start this far below the bottom edge and escape this far
  /// above the top (as a share of the screen height).
  static const edge = 0.12;

  /// How long a popped balloon stays for its burst animation (seconds).
  static const popAnimation = 0.35;

  final math.Random _random;
  final _balloons = <Balloon>[];
  var _phase = BalloonPopPhase.countdown;
  double _countdownLeft;
  double _timeLeft;
  double _sinceSpawn = 0;
  var _nextId = 0;
  var _score = 0;
  var _combo = 0;
  var _bestCombo = 0;
  var _pops = 0;
  var _escapes = 0;

  BalloonPopPhase get phase => _phase;
  List<Balloon> get balloons => List.unmodifiable(_balloons);

  /// Whole seconds left in the countdown (3, 2, 1).
  int get countdownSeconds => _countdownLeft.ceil();
  Duration get timeLeft =>
      Duration(microseconds: (_timeLeft * 1e6).round().clamp(0, 1 << 62));
  int get score => _score;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get pops => _pops;
  int get escapes => _escapes;

  /// The multiplier the next pop gets.
  int get multiplier => math.min(_combo + 1, maxMultiplier);
  bool get passed => _pops >= passPops;

  /// Letters on floating (not popped) balloons.
  Set<String> get visibleSlugs => {
    for (final b in _balloons)
      if (!b.popped) b.letter.slug,
  };

  /// Moves time on by [dt].
  void tick(Duration dt) {
    var seconds = dt.inMicroseconds / 1e6;
    if (seconds <= 0 || _phase == BalloonPopPhase.over) return;
    if (_phase == BalloonPopPhase.countdown) {
      _countdownLeft -= seconds;
      if (_countdownLeft > 0) return;
      seconds = -_countdownLeft; // the rest of this tick is play time
      _countdownLeft = 0;
      _phase = BalloonPopPhase.playing;
      _spawn();
    }
    _timeLeft -= seconds;
    for (final b in _balloons) {
      if (b.popped) {
        b.poppedFor = b.poppedFor! + seconds;
      } else {
        b.y -= b.speed * seconds;
      }
    }
    _balloons.removeWhere((b) {
      if (b.popped) return b.poppedFor! >= popAnimation;
      if (b.y > -edge) return false;
      _escapes++;
      _combo = 0;
      return true;
    });
    if (_timeLeft <= 0 || _escapes >= maxEscapes) {
      _timeLeft = math.max(_timeLeft, 0);
      _phase = BalloonPopPhase.over;
      return;
    }
    _sinceSpawn += seconds;
    if (_sinceSpawn >= spawnEvery.inMicroseconds / 1e6) _spawn();
  }

  /// The learner signed [slug]: pops the lowest floating balloon with it.
  /// Returns the balloon, or null when none carries that letter.
  Balloon? pop(String slug) {
    if (_phase != BalloonPopPhase.playing) return null;
    Balloon? lowest;
    for (final b in _balloons) {
      if (b.popped || b.letter.slug != slug) continue;
      if (lowest == null || b.y > lowest.y) lowest = b;
    }
    if (lowest == null) return null;
    lowest.poppedFor = 0;
    _score += pointsPerPop * multiplier;
    _combo++;
    _bestCombo = math.max(_bestCombo, _combo);
    _pops++;
    return lowest;
  }

  void _spawn() {
    _sinceSpawn = 0;
    final floating = _balloons.where((b) => !b.popped).toList();
    if (floating.length >= maxOnScreen) return;
    // A letter not already floating, so one sign pops one balloon.
    final shown = {for (final b in floating) b.letter.slug};
    final choices = letters.where((l) => !shown.contains(l.slug)).toList();
    if (choices.isEmpty) return;
    final letter = choices[_random.nextInt(choices.length)];
    // A free lane (maxOnScreen lanes across the screen).
    final lanes = [
      for (var i = 0; i < maxOnScreen; i++)
        if (!floating.any((b) => b.x == _lane(i))) _lane(i),
    ];
    final x = lanes.isEmpty
        ? _lane(_random.nextInt(maxOnScreen))
        : lanes[_random.nextInt(lanes.length)];
    final rise = letter.isMotion ? motionRiseSeconds : riseSeconds;
    _balloons.add(
      Balloon(
        id: _nextId++,
        letter: letter,
        x: x,
        y: 1 + edge,
        speed: (1 + 2 * edge) / rise,
      ),
    );
  }

  double _lane(int i) => (i + 0.5) / maxOnScreen;
}
