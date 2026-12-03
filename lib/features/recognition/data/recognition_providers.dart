import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:hand_landmarker/hand_landmarker.dart' as mp;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/feature_flags.dart';
import '../domain/entities/hand_frame.dart';
import '../domain/hand_landmark_source.dart';
import '../domain/letter_classifier.dart';
import 'fake/fake_letter_classifier.dart';
import 'fake/scripted_hand_landmark_source.dart';
import 'fake/synthetic_hands.dart';
import 'mediapipe_hand_landmark_source.dart';
import 'sign_template_source.dart';
import 'tflite_letter_classifier.dart';

export 'fake/synthetic_hands.dart' show FakeCameraScenario;

part 'recognition_providers.g.dart';

/// What the fake camera plays (debug `/gallery` → Fake camera, and
/// `USE_FAKE_CAMERA` runs).
@Riverpod(keepAlive: true)
class FakeCameraSettings extends _$FakeCameraSettings {
  @override
  FakeCameraScenario build() => FakeCameraScenario.correct;

  void set(FakeCameraScenario scenario) => state = scenario;
}

/// Real camera + MediaPipe + TFLite on an Android device, unless
/// `--dart-define=USE_FAKE_CAMERA=true`. Elsewhere (tests, desktop) the
/// scripted fakes run. Tests override this.
@Riverpod(keepAlive: true)
bool useRealRecognition(Ref ref) =>
    !FeatureFlags.fakeCamera && !kIsWeb && Platform.isAndroid;

/// What a camera screen is looking for: a greeting, a word, one letter, or
/// nothing in particular (setup check).
sealed class CameraTarget {
  const CameraTarget();
}

final class GreetingTarget extends CameraTarget {
  const GreetingTarget(this.signId);
  final String signId;

  @override
  bool operator ==(Object other) =>
      other is GreetingTarget && other.signId == signId;

  @override
  int get hashCode => signId.hashCode;
}

final class WordTarget extends CameraTarget {
  const WordTarget(this.letters);
  final List<String> letters;

  @override
  bool operator ==(Object other) =>
      other is WordTarget && other.letters.join() == letters.join();

  @override
  int get hashCode => letters.join().hashCode;
}

/// One fingerspelled letter by its slug (Practice).
final class LetterTarget extends CameraTarget {
  const LetterTarget(this.slug);
  final String slug;

  @override
  bool operator ==(Object other) => other is LetterTarget && other.slug == slug;

  @override
  int get hashCode => Object.hash('letter', slug);
}

final class PracticeTarget extends CameraTarget {
  const PracticeTarget();

  @override
  bool operator ==(Object other) => other is PracticeTarget;

  @override
  int get hashCode => 0;
}

/// The MediaPipe landmarker, created once: the plugin's `dispose` never frees
/// the native landmarker, so it is reused across camera screens.
///
/// GPU first (faster); phones without OpenGL ES 3.1 make MediaPipe's GPU
/// delegate fail at start-up, so it falls back to the CPU delegate.
@Riverpod(keepAlive: true)
mp.HandLandmarkerPlugin handLandmarker(Ref ref) => createHandLandmarker();

/// [handLandmarker]'s GPU → CPU fallback, injectable for tests.
mp.HandLandmarkerPlugin createHandLandmarker({
  mp.HandLandmarkerPlugin Function(mp.HandLandmarkerDelegate delegate)? create,
}) {
  final make =
      create ??
      (delegate) => mp.HandLandmarkerPlugin.create(
        // One: MediaPipe skips its slow palm detection only while it tracks
        // numHands hands, so 2 re-ran it on every one-hand frame (slow to
        // lock on, lost on movement). A second hand is no longer reported.
        numHands: 1,
        minHandDetectionConfidence: 0.5,
        delegate: delegate,
      );
  try {
    final landmarker = make(mp.HandLandmarkerDelegate.gpu);
    MediaPipeHandLandmarkSource.delegate = 'gpu';
    return landmarker;
  } catch (_) {
    final landmarker = make(mp.HandLandmarkerDelegate.cpu);
    MediaPipeHandLandmarkSource.delegate = 'cpu';
    return landmarker;
  }
}

/// The hand landmark source for a camera screen: the front camera through
/// MediaPipe, or a scripted fake replaying the synthetic scenario chosen in
/// `/gallery`. The camera is released when the screen goes away.
@riverpod
HandLandmarkSource handLandmarkSource(Ref ref, CameraTarget target) {
  if (ref.watch(useRealRecognitionProvider)) {
    final source = MediaPipeHandLandmarkSource(
      ref.watch(handLandmarkerProvider),
    );
    ref.onDispose(source.dispose);
    return source;
  }
  final scenario = ref.watch(fakeCameraSettingsProvider);
  final hands = SyntheticHands();
  final List<HandFrame?> script = switch (target) {
    GreetingTarget(:final signId) => hands.greetingScenario(signId, scenario),
    WordTarget(:final letters) => hands.fingerspellScenario(letters, scenario),
    LetterTarget(:final slug) => hands.fingerspellScenario([
      SyntheticHands.glyphForSlug(slug) ??
          SyntheticHands.letterSlugs.keys.first,
    ], scenario),
    PracticeTarget() =>
      scenario == FakeCameraScenario.noHand
          ? hands.fingerspellScenario(const [], scenario)
          : hands.practiceScenario(),
  };
  final source = ScriptedHandLandmarkSource(script, fps: hands.fps);
  ref.onDispose(source.stop);
  return source;
}

/// The fingerspelling classifier, loaded once and kept (recognition.md):
/// the bundled TFLite model on device, the synthetic fake elsewhere.
@Riverpod(keepAlive: true)
Future<LetterClassifier> letterClassifier(Ref ref) async {
  final LetterClassifier classifier = ref.watch(useRealRecognitionProvider)
      ? TfliteLetterClassifier()
      : FakeLetterClassifier();
  ref.onDispose(classifier.dispose);
  await classifier.load();
  return classifier;
}

@Riverpod(keepAlive: true)
SignTemplateSource signTemplateSource(Ref ref) => SignTemplateSource();

/// The movement letters' motion templates, by slug (empty if none bundled).
/// With the scripted fake camera (no movement scenarios) there are none, so
/// every letter goes through the fake classifier.
@Riverpod(keepAlive: true)
Future<Map<String, SignTemplate>> motionLetterTemplates(Ref ref) async =>
    ref.watch(useRealRecognitionProvider)
    ? ref.watch(signTemplateSourceProvider).loadLetters()
    : const {};

/// A greeting's reference templates (null when the sign has none yet).
@Riverpod(keepAlive: true)
Future<SignTemplate?> signTemplate(Ref ref, String signId) =>
    ref.watch(signTemplateSourceProvider).load(signId);
