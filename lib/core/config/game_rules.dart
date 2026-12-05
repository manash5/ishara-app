/// Game constants mirrored from the server (`ishara-systems/docs/game-rules.md`).
/// The server is authoritative; these only drive the UI.
abstract final class GameRules {
  /// Hearts a learner can hold; a wrong non-camera answer costs one.
  static const int maxHearts = 5;

  /// XP for finishing a lesson, plus a bonus for zero mistakes.
  static const int lessonXp = 10;
  static const int perfectBonus = 5;

  /// Hearts refill by one every this many hours.
  static const int heartRefillHours = 4;

  /// Daily goals the API accepts (`dailyGoalMinutes`, docs/api-contract.md),
  /// offered in onboarding (06) and Settings.
  static const List<int> dailyGoalMinutes = [5, 10, 15, 20];

  /// Roughly how long one lesson takes ("10 min a day · 2 lessons").
  static const int minutesPerLesson = 5;

  /// "Can't use camera now" keeps camera exercises off for this long.
  static const int cameraSkipMinutes = 15;

  // ---- Recognition (recognition.md) ----

  // The smoothing window comes with the model
  // (assets/models/fingerspell/metadata.json); the pass marks are set here.

  /// Held letters: the smoothed target probability (0–1) that passes when
  /// held for [fingerspellHold]. The model's own `threshold` (0.85, tuned for
  /// < 5 % wrong-letter accepts) proved too strict for learners on real
  /// phones; a model that ships a lower threshold keeps its own.
  static const double letterPassThreshold = 0.75;

  /// Movement letters: the match score (0–100) that passes. 100 is the
  /// recorded take's `correct` distance or closer, 50 its `almost` distance,
  /// so 70 accepts a little past `correct`. The motion check still applies.
  static const double motionPassScore = 70;

  /// Fingerspelling: the target must stay the top class above the model's
  /// threshold this long to count as matched (ML brief §2: ~0.5 s).
  static const Duration fingerspellHold = Duration(milliseconds: 500);

  /// Fingerspelling: from this smoothed target probability (0–1) the
  /// feedback says "almost".
  static const double fingerspellAlmostScore = 0.5;

  /// Movement letters: hold still this long after the movement to finish
  /// the sign ("Hold the sign for 1 second").
  static const Duration signHold = Duration(seconds: 1);

  /// Movement letters: a recording never runs longer than this.
  static const Duration signMaxDuration = Duration(seconds: 4);

  /// Setup check (09): a good distance puts the palm (wrist → middle MCP)
  /// at this fraction of the frame…
  static const double setupPalmMin = 0.12;

  /// …up to this; bigger means the hand is too close.
  static const double setupPalmMax = 0.35;

  /// Setup check (09): landmarks closer than this to an edge are cut off.
  static const double setupEdgeMargin = 0.02;
}
