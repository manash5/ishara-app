// On-device checks of the real recognition stack (Android phone or
// emulator; no camera needed):
//   flutter test integration_test/recognition_on_device_test.dart -d <device>
//
// 1. The bundled fingerspell_v1.tflite, run through TfliteLetterClassifier on
//    its background isolate, gives the same top label as the Python model for
//    every real NSL23 hand in the parity fixture, after the app's own
//    normaliser (spec v1).
// 2. Inference time per frame on this device.
// 3. The MediaPipe landmarker starts: the CPU delegate, and the app's
//    GPU → CPU fallback (GPU needs OpenGL ES 3.1).
// 4. Front camera → MediaPipe results flow (camera permission pre-granted).
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hand_landmarker/hand_landmarker.dart' as mp;
import 'package:integration_test/integration_test.dart';
import 'package:ishara_app/core/perf/perf_trace.dart';
import 'package:ishara_app/features/recognition/data/mediapipe_hand_landmark_source.dart';
import 'package:ishara_app/features/recognition/data/recognition_providers.dart';
import 'package:ishara_app/features/recognition/data/tflite_letter_classifier.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';
import 'package:ishara_app/features/recognition/domain/hand_landmark_source.dart';
import 'package:ishara_app/features/recognition/domain/landmark_normalizer.dart';

import 'model_parity_cases.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('bundled model on device = Python model (fixture top labels)', (
    tester,
  ) async {
    final classifier = TfliteLetterClassifier();
    await classifier.load();
    addTearDown(classifier.dispose);
    expect(classifier.labels, hasLength(50));
    expect(classifier.labels.last.key, '_other');
    expect(classifier.config.threshold, 0.85);
    expect(classifier.config.window, 8);

    const normalizer = LandmarkNormalizer();
    final mismatches = <String>[];
    for (final (id, raw, w, h, left, expected) in modelParityCases) {
      final features = normalizer.normalize(
        [for (final p in raw) Landmark(p[0], p[1], p[2])],
        imageWidth: w,
        imageHeight: h,
        leftHanded: left,
      )!;
      final probs = await classifier.predict(features);
      expect(probs, hasLength(50));
      expect(probs.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-3));
      var top = 0;
      for (var i = 1; i < probs.length; i++) {
        if (probs[i] > probs[top]) top = i;
      }
      final got = classifier.labels[top].key;
      if (got != expected) mismatches.add('case $id: $got != $expected');
    }
    expect(mismatches, isEmpty, reason: mismatches.join('; '));

    // Inference time per frame (warm), as the app calls it.
    final features = Float64List(63)..[27] = 1;
    for (var i = 0; i < 20; i++) {
      await classifier.predict(features);
    }
    const runs = 300;
    final watch = Stopwatch()..start();
    for (var i = 0; i < runs; i++) {
      await classifier.predict(features);
    }
    final ms = watch.elapsedMicroseconds / runs / 1000;
    binding.reportData = {
      'cases': modelParityCases.length,
      'predict_ms_per_frame': ms,
    };
    // ignore: avoid_print
    print(
      'ON-DEVICE: ${modelParityCases.length}/${modelParityCases.length} '
      'top labels match; predict ${ms.toStringAsFixed(3)} ms/frame',
    );
  });

  testWidgets('MediaPipe CPU delegate starts and stops', (tester) async {
    final landmarker = mp.HandLandmarkerPlugin.create(
      numHands: 2,
      minHandDetectionConfidence: 0.5,
      delegate: mp.HandLandmarkerDelegate.cpu,
    );
    expect(landmarker.landmarkStream, isA<Stream<List<mp.Hand>>>());
    landmarker.dispose();
  });

  testWidgets('the app landmarker starts on this device (GPU or CPU)', (
    tester,
  ) async {
    final landmarker = createHandLandmarker();
    expect(landmarker.landmarkStream, isA<Stream<List<mp.Hand>>>());
  });

  // Needs the camera permission granted beforehand (no one to tap the
  // dialog): adb shell pm grant com.example.ishara_app android.permission.CAMERA
  testWidgets('front camera -> MediaPipe: frames flow, dropped when busy', (
    tester,
  ) async {
    final source = MediaPipeHandLandmarkSource(createHandLandmarker());
    expect(await source.start(), CameraStart.ok);
    expect(source.controller.value?.value.isStreamingImages, isTrue);
    var frames = 0;
    var hands = 0;
    final sub = source.frames().listen((f) {
      frames++;
      if (f != null) hands++;
    });
    const seconds = 6;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: seconds)),
    );
    await sub.cancel();
    await source.stop();
    expect(source.controller.value, isNull, reason: 'camera released');
    final fps = frames / seconds;
    binding.reportData = {...?binding.reportData, 'landmarker_fps': fps};
    // ignore: avoid_print
    print(
      'ON-DEVICE camera: $frames results in ${seconds}s '
      '(${fps.toStringAsFixed(1)}/s), $hands with one hand',
    );
    expect(frames, greaterThan(seconds), reason: 'MediaPipe results arrive');
    await source.dispose();
  });

  // Run with --dart-define=PERF_TRACE=true: the camera source writes IPERF
  // lines (for checking tool/perf_report.dart on real output).
  testWidgets('performance mode logs a camera session', (tester) async {
    final source = MediaPipeHandLandmarkSource(createHandLandmarker());
    expect(await source.start(), CameraStart.ok);
    final sub = source.frames().listen((_) {});
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 5)),
    );
    await sub.cancel();
    await source.dispose();
  }, skip: !kPerfTrace);
}
