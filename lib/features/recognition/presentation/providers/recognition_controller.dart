import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/perf/perf_trace.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../data/recognition_providers.dart';
import '../../domain/entities/hand_frame.dart';
import '../../domain/landmark_normalizer.dart';
import '../../domain/letter_classifier.dart';
import '../../domain/letter_matcher.dart';
import '../../domain/motion_letter_matcher.dart';
import 'camera_session_state.dart';

part 'recognition_controller.g.dart';

/// Whether the bundled fingerspelling model is ready.
enum ModelStatus { loading, ready, failed }

/// What the Practice screen shows for one target letter.
@immutable
class LetterRecognitionState {
  const LetterRecognitionState({
    this.target,
    this.recognition = const NoHandState(),
    this.landmarks,
    this.camera = CameraStatus.starting,
    this.model = ModelStatus.loading,
    this.stats = const RecognitionStats(),
    this.debugLeaders = const [],
    this.motion = false,
  });

  /// The target letter's slug (null until one is picked).
  final String? target;

  /// noHand → tracking(score) → almost(score) → matched (ML brief §2).
  final RecognitionState recognition;

  /// The live hand (0–1, raw camera orientation) for the overlay, or null.
  final List<Offset>? landmarks;
  final CameraStatus camera;
  final ModelStatus model;

  /// Debug-only fps / latency readout.
  final RecognitionStats stats;

  /// Debug builds only: the model's 3 most likely letters (label, smoothed
  /// probability) — shown on screen, never logged.
  final List<(String, double)> debugLeaders;

  /// The target is a movement letter, checked by its motion
  /// ([MotionLetterMatcher]) instead of the still-frame classifier.
  final bool motion;

  LetterRecognitionState copyWith({
    String? target,
    RecognitionState? recognition,
    List<Offset>? landmarks,
    bool clearLandmarks = false,
    CameraStatus? camera,
    ModelStatus? model,
    RecognitionStats? stats,
    List<(String, double)>? debugLeaders,
    bool? motion,
  }) => LetterRecognitionState(
    target: target ?? this.target,
    recognition: recognition ?? this.recognition,
    landmarks: clearLandmarks ? null : landmarks ?? this.landmarks,
    camera: camera ?? this.camera,
    model: model ?? this.model,
    stats: stats ?? this.stats,
    debugLeaders: debugLeaders ?? this.debugLeaders,
    motion: motion ?? this.motion,
  );
}

/// The on-device fingerspelling pipeline for one target letter at a time
/// (recognition.md): front camera → MediaPipe landmarks → normaliser spec v1
/// (x mirrored only for a left-handed learner) → TFLite on a background
/// isolate → [LetterMatcher] (probability smoothing + states). Movement
/// letters with a bundled motion template go to [MotionLetterMatcher]
/// instead (recording → DTW + motion check), in the same states.
///
/// While a frame is being classified the next ones are dropped, never
/// queued. The camera is released when the app is paused and when the screen
/// goes away. Frames and landmarks stay in memory only.
@riverpod
class RecognitionController extends _$RecognitionController {
  static const _normalizer = LandmarkNormalizer();

  final _meter = StatsMeter();
  StreamSubscription<HandFrame?>? _frames;
  CameraLifecycle? _camera;
  LetterClassifier? _classifier;
  LetterMatcher? _matcher;
  MotionLetterMatcher? _motion;
  Map<String, SignTemplate> _motionTemplates = const {};
  bool _leftHanded = false;
  bool _classifying = false;

  @override
  LetterRecognitionState build() {
    // Read once: a profile refresh mustn't restart the camera.
    _leftHanded =
        ref.read(userProfileProvider).value?.dominantHand == Hand.left;

    // The model loads once (keepAlive); listening avoids rebuilding — and
    // reopening the camera — when it finishes.
    ref.listen(letterClassifierProvider, (_, next) => _onModel(next));
    final model = ref.read(letterClassifierProvider);
    ref.listen(motionLetterTemplatesProvider, (_, next) {
      _motionTemplates = next.value ?? const {};
      final target = state.target;
      if (target != null && _motion == null) _useMotionFor(target);
    });
    _motionTemplates = ref.read(motionLetterTemplatesProvider).value ?? {};

    final source = ref.watch(
      handLandmarkSourceProvider(const PracticeTarget()),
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
    _classifier = model.value;
    if (kPerfTrace && _classifier != null) _logModel(_classifier!);
    return LetterRecognitionState(model: _statusOf(model));
  }

  static ModelStatus _statusOf(AsyncValue<LetterClassifier> model) =>
      model.hasError
      ? ModelStatus.failed
      : model.hasValue
      ? ModelStatus.ready
      : ModelStatus.loading;

  void _onModel(AsyncValue<LetterClassifier> next) {
    _classifier = next.value;
    if (kPerfTrace && _classifier != null) _logModel(_classifier!);
    final target = state.target;
    if (_classifier != null && target != null) _matcher = _newMatcher(target);
    state = state.copyWith(model: _statusOf(next));
  }

  static void _logModel(LetterClassifier c) => PerfTracer.instance.info({
    'classifier': c.runtimeType,
    'labels': c.labels.length,
    'threshold': c.config.threshold,
    'window': c.config.window,
  });

  LetterMatcher? _newMatcher(String slug) {
    final classifier = _classifier;
    if (classifier == null) return null;
    if (!classifier.labels.any((l) => l.key == slug)) return null;
    return LetterMatcher(
      labels: classifier.labels,
      config: classifier.config,
      target: slug,
    );
  }

  /// The letter to sign (a model label key, e.g. `ka`). Starts afresh.
  void setTarget(String slug) {
    _matcher = _newMatcher(slug);
    _motion = null;
    state = state.copyWith(
      target: slug,
      recognition: const NoHandState(),
      clearLandmarks: true,
      motion: false,
    );
    _useMotionFor(slug);
  }

  /// A movement letter with a motion template is checked by its motion.
  void _useMotionFor(String slug) {
    final template = _motionTemplates[slug];
    if (template == null) return;
    _motion = MotionLetterMatcher(template: template, leftHanded: _leftHanded);
    state = state.copyWith(motion: true, recognition: const NoHandState());
  }

  /// Try again: forget the match and listen afresh.
  void reset() {
    _matcher?.reset();
    _motion?.reset();
    state = state.copyWith(recognition: const NoHandState());
  }

  /// After the learner allowed the camera (or closed the settings).
  Future<void> retryCamera() async {
    state = state.copyWith(camera: CameraStatus.starting);
    await _camera?.start();
  }

  Future<void> _onFrame(HandFrame? frame) async {
    final matcher = _matcher;
    final classifier = _classifier;
    if (_motion case final motion?) {
      // Movement letter: cheap DTW on the UI isolate, no classifier.
      final recognition = motion.add(frame);
      state = frame == null
          ? state.copyWith(recognition: recognition, clearLandmarks: true)
          : state.copyWith(
              recognition: recognition,
              landmarks: overlayPoints(frame),
            );
      return;
    }
    if (frame == null) {
      final update = matcher?.add(null, Duration.zero);
      state = state.copyWith(
        recognition: update?.state ?? const NoHandState(),
        clearLandmarks: true,
      );
      return;
    }
    final key = frame.timestamp.inMicroseconds;
    if (matcher == null || classifier == null) {
      // No target or model yet: just show the hand.
      if (kPerfTrace) PerfTracer.instance.skipped(key);
      state = state.copyWith(landmarks: overlayPoints(frame));
      return;
    }
    if (_classifying) {
      if (kPerfTrace) PerfTracer.instance.droppedAtClassifier(key);
      return; // busy: drop this frame, never queue
    }
    Float64List? features;
    try {
      features = _normalizer.normalizeFrame(frame, leftHanded: _leftHanded);
    } on ArgumentError {
      features = null; // A malformed detection: skip the frame.
    }
    if (features == null) {
      if (kPerfTrace) PerfTracer.instance.skipped(key);
      return; // No usable hand scale: skip the frame.
    }

    final watch = Stopwatch()..start();
    _classifying = true;
    final Float32List probabilities;
    try {
      probabilities = await classifier.predict(features);
    } catch (_) {
      if (kPerfTrace) PerfTracer.instance.skipped(key);
      return; // One failed inference: wait for the next frame.
    } finally {
      _classifying = false;
    }
    if (kPerfTrace) PerfTracer.instance.classified(key);
    // The screen may have gone, or the target changed, while it ran.
    if (!ref.mounted || !identical(matcher, _matcher)) {
      if (kPerfTrace) PerfTracer.instance.skipped(key);
      return;
    }
    final update = matcher.add(probabilities, frame.timestamp);
    state = state.copyWith(
      recognition: update.state,
      landmarks: overlayPoints(frame),
      stats: _meter.record(frame.timestamp, watch.elapsed),
      debugLeaders: kDebugMode || kPerfTrace
          ? [for (final (l, p) in update.leaders) (l.glyph ?? l.key, p)]
          : null,
    );
    if (kPerfTrace) PerfTracer.instance.stateSet(key);
  }
}
