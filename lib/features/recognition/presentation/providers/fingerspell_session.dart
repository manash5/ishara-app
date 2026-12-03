import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../data/recognition_providers.dart';
import '../../domain/entities/hand_frame.dart';
import '../../domain/landmark_normalizer.dart';
import '../../domain/letter_classifier.dart';
import '../../domain/letter_matcher.dart';
import '../../domain/motion_letter_matcher.dart';
import 'camera_session_state.dart';

part 'fingerspell_session.g.dart';

/// Where fingerspelling a word (Figma 25) stands.
@immutable
class FingerspellState {
  const FingerspellState({
    this.hand = HandStatus.noHand,
    this.landmarks,
    this.letterIndex = 0,
    this.candidate,
    this.holdProgress = 0,
    this.accepted,
    this.outcome,
    this.wrongLetter,
    this.camera = CameraStatus.starting,
    this.stats = const RecognitionStats(),
  });

  final HandStatus hand;
  final List<Offset>? landmarks;

  /// The letter the learner is on (word mode).
  final int letterIndex;

  /// The letter (glyph) currently held above the threshold, not yet accepted.
  final String? candidate;
  final double holdProgress;

  /// The last accepted letter (glyph).
  final String? accepted;

  /// Word mode: correct once the whole word is spelled; almost when another
  /// letter was held. The session pauses on an outcome until
  /// [FingerspellSession.restart].
  final RecognitionOutcome? outcome;
  final String? wrongLetter;
  final CameraStatus camera;
  final RecognitionStats stats;

  FingerspellState copyWith({CameraStatus? camera}) => FingerspellState(
    hand: hand,
    landmarks: landmarks,
    letterIndex: letterIndex,
    candidate: candidate,
    holdProgress: holdProgress,
    accepted: accepted,
    outcome: outcome,
    wrongLetter: wrongLetter,
    camera: camera ?? this.camera,
    stats: stats,
  );
}

/// Runs fingerspelling for a lesson word (recognition.md): camera →
/// normaliser (dominant hand from the profile) → classifier → [LetterMatcher]
/// for the current letter. The word's letters are glyphs; the model's labels
/// map them to its keys. A movement letter with a bundled motion template is
/// checked by its motion ([MotionLetterMatcher]) instead.
///
/// [lettersKey] is the word's letters joined with `|`; empty = free spelling,
/// where every letter held above the threshold is just shown as accepted.
@riverpod
class FingerspellSession extends _$FingerspellSession {
  static const _normalizer = LandmarkNormalizer();

  final _meter = StatsMeter();
  StreamSubscription<HandFrame?>? _frames;
  CameraLifecycle? _camera;
  LetterClassifier? _classifier;
  LetterMatcher? _matcher;
  MotionLetterMatcher? _motion;
  Map<String, SignTemplate> _motionTemplates = const {};
  late List<String> _letters;
  bool _leftHanded = false;
  bool _classifying = false;

  /// The letter just completed: still holding it while moving on to the
  /// next one is not a mistake, until the hand shows something else.
  String? _justDone;

  /// The family key for [letters].
  static String keyFor(List<String> letters) => letters.join('|');

  bool get _free => _letters.isEmpty;

  @override
  FingerspellState build(String lettersKey) {
    _letters = lettersKey.isEmpty ? const [] : lettersKey.split('|');
    _leftHanded =
        ref.read(userProfileProvider).value?.dominantHand == Hand.left;
    final classifier = ref.watch(letterClassifierProvider).value;
    // Listened, not watched: templates arriving mustn't restart the camera.
    ref.listen(motionLetterTemplatesProvider, (_, next) {
      _motionTemplates = next.value ?? const {};
      final classifier = _classifier;
      final matcher = _matcher;
      // Only when the current letter turns out to be a movement letter.
      if (classifier != null &&
          matcher != null &&
          _motion == null &&
          state.outcome == null &&
          _motionTemplates.containsKey(matcher.target)) {
        _matcher = _matcherFor(classifier, state.letterIndex);
      }
    });
    _motionTemplates = ref.read(motionLetterTemplatesProvider).value ?? {};
    _classifier = classifier;
    _matcher = classifier == null ? null : _matcherFor(classifier, 0);
    final source = ref.watch(
      handLandmarkSourceProvider(
        _free ? const PracticeTarget() : WordTarget(_letters),
      ),
    );
    _frames = source.frames().listen(_onFrame);
    final camera = _camera = CameraLifecycle(
      source,
      onStatus: (s) {
        if (ref.mounted) state = state.copyWith(camera: s);
      },
    )..attach();
    ref.onDispose(() {
      _frames?.cancel();
      unawaited(camera.dispose());
    });
    return const FingerspellState();
  }

  /// The matcher for letter [index]; free spelling targets `_other`, so any
  /// held letter is reported as "held other".
  LetterMatcher _matcherFor(LetterClassifier classifier, int index) {
    final key = _free
        ? ClassLabel.otherKey
        : _keyOf(classifier, _letters[index]);
    final template = _free ? null : _motionTemplates[key];
    _motion = template == null
        ? null
        : MotionLetterMatcher(template: template, leftHanded: _leftHanded);
    return LetterMatcher(
      labels: classifier.labels,
      config: classifier.config,
      target: key,
    );
  }

  static String _keyOf(LetterClassifier classifier, String glyph) => classifier
      .labels
      .firstWhere(
        (l) => l.glyph == glyph || l.key == glyph,
        orElse: () => throw ArgumentError.value(
          glyph,
          'letter',
          'not a letter the model knows',
        ),
      )
      .key;

  Future<void> _onFrame(HandFrame? frame) async {
    final classifier = _classifier;
    final matcher = _matcher;
    if (state.outcome != null || classifier == null || matcher == null) return;
    if (_motion case final motion?) {
      _onMotionFrame(motion, frame, classifier);
      return;
    }
    if (frame == null) {
      matcher.add(null, Duration.zero);
      _justDone = null;
      state = FingerspellState(
        letterIndex: state.letterIndex,
        accepted: state.accepted,
        camera: state.camera,
        stats: state.stats,
      );
      return;
    }
    if (_classifying) return; // busy: drop this frame, never queue
    final Float64List? features;
    try {
      features = _normalizer.normalizeFrame(frame, leftHanded: _leftHanded);
    } on ArgumentError {
      return; // A malformed detection: skip the frame.
    }
    if (features == null) return; // No usable hand scale: skip the frame.
    final watch = Stopwatch()..start();
    _classifying = true;
    final Float32List probabilities;
    try {
      probabilities = await classifier.predict(features);
    } finally {
      _classifying = false;
    }
    if (!ref.mounted || state.outcome != null) return;
    final update = matcher.add(probabilities, frame.timestamp);
    if (update.top?.key != _justDone) _justDone = null;
    final heldOther = update.heldOther?.key == _justDone
        ? null
        : update.heldOther;

    var index = state.letterIndex;
    RecognitionOutcome? outcome;
    String? wrong;
    String? accepted;
    if (_free) {
      accepted = heldOther?.glyph;
    } else if (update.state is MatchedState) {
      accepted = _letters[index];
      _justDone = matcher.target;
      if (index + 1 == _letters.length) {
        outcome = RecognitionOutcome.correct;
      } else {
        index++;
        _matcher = _matcherFor(classifier, index);
      }
    } else if (heldOther case final other?) {
      outcome = RecognitionOutcome.almost;
      wrong = other.glyph ?? other.key;
      accepted = wrong;
    }
    final top = update.top;
    final leading = top != null && top.isLetter && update.holdProgress > 0
        ? top
        : null;
    state = FingerspellState(
      hand: leading != null ? HandStatus.holding : HandStatus.handDetected,
      landmarks: overlayPoints(frame),
      letterIndex: index,
      candidate: accepted == null ? leading?.glyph : null,
      holdProgress: accepted == null ? update.holdProgress : 0,
      accepted: accepted ?? state.accepted,
      outcome: outcome,
      wrongLetter: wrong,
      camera: state.camera,
      stats: _meter.record(frame.timestamp, watch.elapsed),
    );
  }

  /// A movement letter: only a matched movement moves the word on; a try
  /// that misses just shows its score (camera mistakes never cost hearts).
  void _onMotionFrame(
    MotionLetterMatcher motion,
    HandFrame? frame,
    LetterClassifier classifier,
  ) {
    final recognition = motion.add(frame);
    var index = state.letterIndex;
    RecognitionOutcome? outcome;
    String? accepted;
    if (recognition is MatchedState) {
      accepted = _letters[index];
      _justDone = _matcher?.target;
      if (index + 1 == _letters.length) {
        outcome = RecognitionOutcome.correct;
      } else {
        index++;
        _matcher = _matcherFor(classifier, index);
      }
    }
    state = FingerspellState(
      hand: frame == null
          ? HandStatus.noHand
          : motion.holdProgress > 0
          ? HandStatus.holding
          : HandStatus.handDetected,
      landmarks: frame == null ? null : overlayPoints(frame),
      letterIndex: index,
      candidate: accepted == null && motion.holdProgress > 0
          ? _letters[state.letterIndex]
          : null,
      holdProgress: accepted == null ? motion.holdProgress : 0,
      accepted: accepted ?? state.accepted,
      outcome: outcome,
      camera: state.camera,
      stats: state.stats,
    );
  }

  /// Try again: keep the letters done so far and listen afresh.
  void restart() {
    _matcher?.reset();
    _motion?.reset();
    state = FingerspellState(
      letterIndex: state.letterIndex,
      camera: state.camera,
      stats: state.stats,
    );
  }

  /// After the learner allowed the camera (or it came back).
  Future<void> retryCamera() async => _camera?.start();
}
