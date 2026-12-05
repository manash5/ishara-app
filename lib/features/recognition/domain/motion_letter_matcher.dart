import '../../../core/config/game_rules.dart';
import 'dtw_matcher.dart';
import 'entities/hand_frame.dart';
import 'letter_matcher.dart';
import 'motion_features.dart';
import 'sign_scorer.dart';
import 'sign_sequence_recorder.dart';

/// Feedback for one movement letter (आ उ ऊ ए ऐ ओ औ अं अः), in the same states
/// as [LetterMatcher] so Practice shows it the same way:
///
/// - no hand → [NoHandState];
/// - recording (sign the movement, then hold still for [SignSequenceRecorder]'s
///   hold) → [TrackingState], or [AlmostState] while holding after moving;
/// - recording done → DTW against the letter's NSL23 templates
///   ([SignTemplate.motion]) + the motion check: correct → [MatchedState]
///   (kept until [reset]) from a score of [passScore]; almost / wrong → [AlmostState] / [TrackingState]
///   with the score, shown for [showResult] before the next try.
///
/// Score (0–100): 100 at the `correct` distance or closer, 50 at `almost`,
/// 0 at twice `almost`. Practice feedback, not verified recognition. Frames
/// live in memory only.
class MotionLetterMatcher {
  MotionLetterMatcher({
    required this.template,
    this.leftHanded = false,
    this.showResult = const Duration(milliseconds: 1500),
    this.passScore = GameRules.motionPassScore,
    SignSequenceRecorder? recorder,
  }) : assert(template.motion != null, 'not a movement-letter template'),
       _recorder = recorder ?? SignSequenceRecorder();

  final SignTemplate template;
  final bool leftHanded;
  final Duration showResult;

  /// The score (0–100) that passes ([GameRules.motionPassScore]).
  final double passScore;

  static const _motion = MotionFeatures();
  static const _dtw = DtwMatcher();
  static const _scorer = SignScorer();

  final SignSequenceRecorder _recorder;
  final _frames = <MotionFrame>[];
  MatchedState? _matched;
  RecognitionState? _result;
  Duration? _resultAt;

  /// The last finished try (null before the first).
  RecognitionOutcome? lastOutcome;

  /// How far through the final hold the learner is (0–1).
  double get holdProgress => _recorder.holdProgress;

  /// Adds one camera frame (null = no hand).
  RecognitionState add(HandFrame? hand) {
    final matched = _matched;
    if (matched != null) return matched;
    final frame = hand == null
        ? null
        : _motion.frame(hand, leftHanded: leftHanded);
    if (frame == null) {
      _recorder.reset();
      _frames.clear();
      return hand == null ? const NoHandState() : _shown(hand.timestamp);
    }
    if (!_recorder.recording) _frames.clear();
    _frames.add(frame);
    // The recorder sees the movement view, relative to its first frame.
    final view = _motion.movementView([_frames.first, frame]).last;
    final recording = _recorder.add(view, hand!.timestamp);
    if (recording == null) {
      return _recorder.holdProgress > 0
          ? AlmostState(_result?.score ?? 0)
          : _shown(hand.timestamp);
    }
    final tried = List<MotionFrame>.of(
      _frames.sublist(_frames.length - recording.length),
    );
    _frames.clear();
    return _judge(tried, hand.timestamp);
  }

  RecognitionState _judge(List<MotionFrame> recording, Duration time) {
    final info = template.motion!;
    final active = _motion.activeFrames(recording);
    final features = _motion.features(
      active,
      leftHanded: leftHanded,
      pathWeight: info.pathWeight,
      zWeight: info.zWeight,
    );
    final match = _dtw.bestMatch(features, template);
    final moved =
        _motion.motionAmount(active) >=
        info.gate * info.amounts[match.recording];
    final score = scoreOf(match.distance, template.thresholds);
    var outcome = score >= passScore
        ? RecognitionOutcome.correct
        : _scorer.score(match.distance, template.thresholds);
    if (outcome == RecognitionOutcome.correct && !moved) {
      outcome = RecognitionOutcome.almost; // right shape, but no movement
    }
    lastOutcome = outcome;
    final RecognitionState state = switch (outcome) {
      RecognitionOutcome.correct => _matched = MatchedState(score),
      RecognitionOutcome.almost => AlmostState(score),
      RecognitionOutcome.wrong => TrackingState(score),
    };
    _result = state;
    _resultAt = time;
    return state;
  }

  /// The last result while it is still on screen, else "keep going".
  RecognitionState _shown(Duration time) {
    final at = _resultAt;
    if (_result != null && at != null && time - at < showResult) {
      return _result!;
    }
    return const TrackingState(0);
  }

  /// 0–100 from a DTW distance and the letter's thresholds.
  static double scoreOf(double distance, DtwThresholds t) {
    if (distance <= t.correct) return 100;
    if (distance <= t.almost) {
      return 100 - 50 * (distance - t.correct) / (t.almost - t.correct);
    }
    final far = 2 * t.almost;
    if (distance >= far) return 0;
    return 50 * (far - distance) / (far - t.almost);
  }

  /// Start afresh (forget a match).
  void reset() {
    _recorder.reset();
    _frames.clear();
    _matched = null;
    _result = null;
    _resultAt = null;
    lastOutcome = null;
  }
}
