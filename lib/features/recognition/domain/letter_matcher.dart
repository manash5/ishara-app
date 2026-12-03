import 'dart:typed_data';

import '../../../core/config/game_rules.dart';
import 'letter_classifier.dart';
import 'probability_smoother.dart';

/// Feedback for one target letter (ML brief §2):
/// `noHand → tracking(score) → almost(score) → matched`.
/// [score] is the smoothed probability of the target × 100 — shown as a
/// "match score", never "accuracy".
sealed class RecognitionState {
  const RecognitionState(this.score);

  /// 0–100.
  final double score;
}

final class NoHandState extends RecognitionState {
  const NoHandState() : super(0);
}

/// A hand is visible but doesn't look like the target yet.
final class TrackingState extends RecognitionState {
  const TrackingState(super.score);
}

/// Close: the target leads or is likely, but not yet steady above the
/// threshold for long enough.
final class AlmostState extends RecognitionState {
  const AlmostState(super.score);
}

/// The target was the top class above the threshold for [GameRules.fingerspellHold].
/// Stays until [LetterMatcher.reset] / a new target.
final class MatchedState extends RecognitionState {
  const MatchedState(super.score);
}

/// One frame's result.
class MatchUpdate {
  const MatchUpdate(
    this.state, {
    this.top,
    this.heldOther,
    this.holdProgress = 0,
    this.leaders = const [],
  });

  final RecognitionState state;

  /// The smoothed top class (null without a hand).
  final ClassLabel? top;

  /// A different letter that has just been held above the threshold for the
  /// hold time (reported once per hold) — a lesson's "wrong letter".
  final ClassLabel? heldOther;

  /// How far through the hold the letter that currently leads above the
  /// threshold is (0–1): the target, or else another letter.
  final double holdProgress;

  /// The 3 most likely classes after smoothing, most likely first, for the
  /// debug readout (empty without a hand).
  final List<(ClassLabel, double)> leaders;
}

/// Smooths the classifier's probabilities and decides the feedback state for
/// one target letter. Pure Dart; time comes from the frame timestamps.
class LetterMatcher {
  LetterMatcher({
    required this.labels,
    required this.config,
    required String target,
    this.hold = GameRules.fingerspellHold,
    this.almostScore = GameRules.fingerspellAlmostScore,
  }) : _smoother = ProbabilitySmoother(config.window) {
    this.target = target;
  }

  final List<ClassLabel> labels;
  final ClassifierConfig config;
  final Duration hold;

  /// Smoothed target probability (0–1) from which the state is "almost".
  final double almostScore;

  final ProbabilitySmoother _smoother;
  late String _target;
  late int _targetIndex;
  Duration? _targetSince;
  int? _otherIndex;
  Duration? _otherSince;
  bool _otherReported = false;
  MatchedState? _matched;

  String get target => _target;

  /// Switches to [key] (a label key, e.g. `ka`) and starts afresh.
  set target(String key) {
    final index = labels.indexWhere((l) => l.key == key);
    if (index < 0) {
      throw ArgumentError.value(key, 'target', 'not a model label');
    }
    _target = key;
    _targetIndex = index;
    reset();
  }

  /// Adds one frame: the classifier's probabilities, or null when no single
  /// hand is in view. [time] is the frame timestamp.
  MatchUpdate add(Float32List? probabilities, Duration time) {
    if (probabilities == null) {
      _smoother.reset();
      _targetSince = null;
      _clearOther();
      return MatchUpdate(_matched ?? const NoHandState());
    }
    if (probabilities.length != labels.length) {
      throw ArgumentError('expected ${labels.length} probabilities');
    }
    final mean = _smoother.add(probabilities);
    var topIndex = 0;
    for (var i = 1; i < mean.length; i++) {
      if (mean[i] > mean[topIndex]) topIndex = i;
    }
    final top = labels[topIndex];
    final p = mean[_targetIndex];
    final score = p * 100;

    final heldOther = _trackOther(topIndex, mean[topIndex], time);
    final order = List<int>.generate(mean.length, (i) => i)
      ..sort((a, b) => mean[b].compareTo(mean[a]));
    final leaders = [for (final i in order.take(3)) (labels[i], mean[i])];
    final matched = _matched;
    if (matched != null) {
      return MatchUpdate(
        matched,
        top: top,
        heldOther: heldOther,
        holdProgress: 1,
        leaders: leaders,
      );
    }

    final RecognitionState state;
    if (topIndex == _targetIndex && p >= config.threshold) {
      final since = _targetSince ??= time;
      if (time - since >= hold) {
        state = _matched = MatchedState(score);
      } else {
        state = AlmostState(score);
      }
    } else {
      _targetSince = null;
      state = topIndex == _targetIndex || p >= almostScore
          ? AlmostState(score)
          : TrackingState(score);
    }
    final since = _targetSince ?? _otherSince;
    final progress = since == null
        ? 0.0
        : ((time - since).inMicroseconds / hold.inMicroseconds).clamp(0.0, 1.0);
    return MatchUpdate(
      state,
      top: top,
      heldOther: heldOther,
      holdProgress: progress,
      leaders: leaders,
    );
  }

  ClassLabel? _trackOther(int topIndex, double p, Duration time) {
    final isOther =
        topIndex != _targetIndex &&
        labels[topIndex].isLetter &&
        p >= config.threshold;
    if (!isOther) {
      _clearOther();
      return null;
    }
    if (_otherIndex != topIndex) {
      _otherIndex = topIndex;
      _otherSince = time;
      _otherReported = false;
    }
    if (!_otherReported && time - _otherSince! >= hold) {
      _otherReported = true;
      return labels[topIndex];
    }
    return null;
  }

  void _clearOther() {
    _otherIndex = null;
    _otherSince = null;
    _otherReported = false;
  }

  /// Forgets everything (Try again / next letter).
  void reset() {
    _smoother.reset();
    _targetSince = null;
    _clearOther();
    _matched = null;
  }
}
