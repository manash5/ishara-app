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

part 'balloon_pop_session.g.dart';

/// What the Balloon Pop camera sees.
@immutable
class BalloonPopSessionState {
  const BalloonPopSessionState({
    this.hand = HandStatus.noHand,
    this.landmarks,
    this.candidate,
    this.holdProgress = 0,
    this.signed,
    this.signedCount = 0,
    this.camera = CameraStatus.starting,
    this.stats = const RecognitionStats(),
  });

  final HandStatus hand;
  final List<Offset>? landmarks;

  /// The balloon letter (slug) being held, not yet signed.
  final String? candidate;
  final double holdProgress;

  /// The last letter (slug) the learner signed, and how many signs so far:
  /// a new sign increments [signedCount], even for the same letter.
  final String? signed;
  final int signedCount;
  final CameraStatus camera;
  final RecognitionStats stats;

  BalloonPopSessionState copyWith({CameraStatus? camera}) =>
      BalloonPopSessionState(
        hand: hand,
        landmarks: landmarks,
        candidate: candidate,
        holdProgress: holdProgress,
        signed: signed,
        signedCount: signedCount,
        camera: camera ?? this.camera,
        stats: stats,
      );
}

/// The recognition behind Balloon Pop (docs/game-rules.md → Camera
/// checkpoint): camera → normaliser → classifier → a [LetterMatcher] whose
/// target is `_other`, so every letter held above the threshold for the hold
/// time is reported once ("held other"); one that is on a balloon counts as
/// signed. Movement letters with a motion template are checked by a
/// [MotionLetterMatcher] each, only while their balloon is visible
/// ([setVisible]). Frames and landmarks stay in memory (privacy rule).
///
/// [slugsKey] is the balloon letters' slugs joined with `|`.
@riverpod
class BalloonPopSession extends _$BalloonPopSession {
  static const _normalizer = LandmarkNormalizer();

  final _meter = StatsMeter();
  StreamSubscription<HandFrame?>? _frames;
  CameraLifecycle? _camera;
  LetterClassifier? _classifier;
  LetterMatcher? _matcher;
  Map<String, SignTemplate> _templates = const {};
  final _motion = <String, MotionLetterMatcher>{};
  late Set<String> _slugs;
  bool _leftHanded = false;
  bool _classifying = false;

  /// The family key for [slugs].
  static String keyFor(Iterable<String> slugs) => slugs.join('|');

  @override
  BalloonPopSessionState build(String slugsKey) {
    final slugs = slugsKey.split('|');
    _slugs = slugs.toSet();
    _leftHanded =
        ref.read(userProfileProvider).value?.dominantHand == Hand.left;
    final classifier = _classifier = ref.watch(letterClassifierProvider).value;
    _matcher = classifier == null
        ? null
        : LetterMatcher(
            labels: classifier.labels,
            config: classifier.config,
            target: ClassLabel.otherKey,
          );
    // Listened, not watched: templates arriving mustn't restart the camera.
    ref.listen(
      motionLetterTemplatesProvider,
      (_, next) => _templates = next.value ?? const {},
    );
    _templates = ref.read(motionLetterTemplatesProvider).value ?? const {};
    final source = ref.watch(
      handLandmarkSourceProvider(BalloonPopTarget(slugs)),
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
    return const BalloonPopSessionState();
  }

  /// The letters on floating balloons: only their movement letters are
  /// listened for (a movement try takes a while, so it isn't wasted on a
  /// letter with no balloon).
  void setVisible(Set<String> slugs) {
    _motion.removeWhere((slug, _) => !slugs.contains(slug));
    for (final slug in slugs) {
      final template = _templates[slug];
      if (template == null || _motion.containsKey(slug)) continue;
      _motion[slug] = MotionLetterMatcher(
        template: template,
        leftHanded: _leftHanded,
      );
    }
  }

  Future<void> _onFrame(HandFrame? frame) async {
    final signedByMotion = _onMotion(frame);
    final classifier = _classifier;
    final matcher = _matcher;
    if (frame == null || classifier == null || matcher == null) {
      matcher?.add(null, Duration.zero);
      state = BalloonPopSessionState(
        signed: signedByMotion ?? state.signed,
        signedCount: state.signedCount + (signedByMotion == null ? 0 : 1),
        landmarks: frame == null ? null : overlayPoints(frame),
        hand: frame == null ? HandStatus.noHand : HandStatus.handDetected,
        camera: state.camera,
        stats: state.stats,
      );
      return;
    }
    if (signedByMotion != null) {
      _emit(signedByMotion, frame, state.stats);
      return;
    }
    if (_classifying) return; // busy: drop this frame, never queue
    final Float64List? features;
    try {
      features = _normalizer.normalizeFrame(frame, leftHanded: _leftHanded);
    } on ArgumentError {
      return; // A malformed detection: skip the frame.
    }
    if (features == null) return;
    final watch = Stopwatch()..start();
    _classifying = true;
    final Float32List probabilities;
    try {
      probabilities = await classifier.predict(features);
    } finally {
      _classifying = false;
    }
    if (!ref.mounted) return;
    final update = matcher.add(probabilities, frame.timestamp);
    final stats = _meter.record(frame.timestamp, watch.elapsed);
    final held = update.heldOther == null ? null : _slugOf(update.heldOther!);
    if (held != null) {
      _emit(held, frame, stats);
      return;
    }
    final top = update.top;
    final leading = top != null && update.holdProgress > 0
        ? _slugOf(top)
        : null;
    state = BalloonPopSessionState(
      hand: leading != null ? HandStatus.holding : HandStatus.handDetected,
      landmarks: overlayPoints(frame),
      candidate: leading,
      holdProgress: leading == null ? 0 : update.holdProgress,
      signed: state.signed,
      signedCount: state.signedCount,
      camera: state.camera,
      stats: stats,
    );
  }

  /// Feeds the visible movement letters; returns the one just signed.
  String? _onMotion(HandFrame? frame) {
    String? signed;
    for (final MapEntry(key: slug, value: motion) in _motion.entries) {
      if (motion.add(frame) is MatchedState && signed == null) {
        signed = slug;
        motion.reset();
      }
    }
    return signed;
  }

  void _emit(String slug, HandFrame frame, RecognitionStats stats) {
    state = BalloonPopSessionState(
      hand: HandStatus.holding,
      landmarks: overlayPoints(frame),
      signed: slug,
      signedCount: state.signedCount + 1,
      camera: state.camera,
      stats: stats,
    );
  }

  /// A balloon letter's slug for a model label (labels are keyed by slug),
  /// or null for `_other` and letters with no balloon. Movement letters
  /// with a template are left to their motion matcher.
  String? _slugOf(ClassLabel label) {
    if (!label.isLetter || !_slugs.contains(label.key)) return null;
    if (_templates.containsKey(label.key)) return null;
    return label.key;
  }

  /// After the learner allowed the camera (or it came back).
  Future<void> retryCamera() async => _camera?.start();
}
