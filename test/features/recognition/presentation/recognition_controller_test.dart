import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/profile/domain/entities/user_profile.dart';
import 'package:ishara_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:ishara_app/features/recognition/data/fake/synthetic_hands.dart';
import 'package:ishara_app/features/recognition/data/recognition_providers.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';
import 'package:ishara_app/features/recognition/domain/hand_landmark_source.dart';
import 'package:ishara_app/features/recognition/domain/letter_classifier.dart';
import 'package:ishara_app/features/recognition/domain/letter_matcher.dart';
import 'package:ishara_app/features/recognition/presentation/providers/camera_session_state.dart';
import 'package:ishara_app/features/recognition/presentation/providers/recognition_controller.dart';

import '../../../helpers/mock_api.dart';
import '../../gamification/test_profile.dart';

/// A camera the test drives frame by frame.
class _Source implements HandLandmarkSource {
  _Source([this.result = CameraStart.ok]);

  CameraStart result;
  final _frames = StreamController<HandFrame?>.broadcast();
  int starts = 0;
  int stops = 0;

  void send(HandFrame? frame) => _frames.add(frame);

  @override
  Stream<HandFrame?> frames() => _frames.stream;

  @override
  Future<CameraStart> start() async {
    starts++;
    return result;
  }

  @override
  Future<void> stop() async => stops++;
}

/// Returns [next] for every frame; [gate] holds a prediction back (busy).
class _Classifier implements LetterClassifier {
  Float32List next = Float32List.fromList([0, 0, 1]);
  Completer<void>? gate;
  final seen = <Float64List>[];

  @override
  final labels = const [
    ClassLabel('ka', 'क'),
    ClassLabel('kha', 'ख'),
    ClassLabel('_other', null),
  ];

  @override
  final config = const ClassifierConfig(threshold: 0.85, window: 1);

  @override
  Future<void> load() async {}

  @override
  Future<Float32List> predict(Float64List features) async {
    seen.add(features);
    await gate?.future;
    return next;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const frameTime = Duration(milliseconds: 33);
  final hand = SyntheticHands().frame(
    SyntheticHands.letterPoses['क']!,
    time: Duration.zero,
  );
  HandFrame at(int i) => HandFrame(
    landmarks: hand.landmarks,
    timestamp: frameTime * i,
    imageWidth: 480,
    imageHeight: 640,
  );

  late _Source source;
  late _Classifier classifier;
  late ProviderContainer c;

  ProviderContainer make({Hand hand = Hand.right, _Source? camera}) {
    source = camera ?? _Source();
    classifier = _Classifier();
    final container = ProviderContainer(
      overrides: [
        ...mockApiOverrides(),
        handLandmarkSourceProvider(const PracticeTarget())
            .overrideWithValue(source),
        letterClassifierProvider.overrideWithValue(AsyncData(classifier)),
        userProfileProvider.overrideWithValue(
          AsyncData(testProfile().copyWith(dominantHand: hand)),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(recognitionControllerProvider, (_, _) {});
    return container;
  }

  LetterRecognitionState state() => c.read(recognitionControllerProvider);

  /// Sends frames [from]..[to) with [probs] and lets each prediction finish.
  Future<void> play(int from, int to, List<double> probs) async {
    classifier.next = Float32List.fromList(probs);
    for (var i = from; i < to; i++) {
      source.send(at(i));
      await pumpEventQueue();
    }
  }

  setUp(() {
    c = make();
    c.read(recognitionControllerProvider.notifier).setTarget('ka');
  });

  test('starts the camera; ready once it opens; model ready', () async {
    await pumpEventQueue();
    expect(source.starts, 1);
    expect(state().camera, CameraStatus.ready);
    expect(state().model, ModelStatus.ready);
    expect(state().recognition, isA<NoHandState>());
  });

  test('no hand → noHand, and the overlay clears', () async {
    await play(0, 2, [0.1, 0.1, 0.8]);
    expect(state().landmarks, isNotNull);
    source.send(null);
    await pumpEventQueue();
    expect(state().recognition, isA<NoHandState>());
    expect(state().landmarks, isNull);
  });

  test('tracking with the score = target probability x 100', () async {
    await play(0, 3, [0.2, 0.1, 0.7]);
    expect(state().recognition, isA<TrackingState>());
    expect(state().recognition.score, closeTo(20, 1e-3));
  });

  test('almost when the target leads below the threshold', () async {
    await play(0, 3, [0.6, 0.3, 0.1]);
    expect(state().recognition, isA<AlmostState>());
  });

  test('matched after ~0.5 s above the threshold, and it stays', () async {
    await play(0, 10, [0.9, 0.05, 0.05]);
    expect(
      state().recognition,
      isA<AlmostState>(),
      reason: '0.3 s is not enough',
    );
    await play(10, 20, [0.9, 0.05, 0.05]);
    expect(state().recognition, isA<MatchedState>());
    await play(20, 22, [0.0, 0.0, 1.0]);
    expect(state().recognition, isA<MatchedState>());
  });

  test(
    'threshold edge: at the threshold matches, just below does not',
    () async {
      await play(0, 20, [0.85, 0.10, 0.05]);
      expect(state().recognition, isA<MatchedState>());
      c.read(recognitionControllerProvider.notifier).reset();
      await play(20, 40, [0.849, 0.10, 0.051]);
      expect(state().recognition, isA<AlmostState>());
    },
  );

  test('a new target or Try again starts afresh', () async {
    await play(0, 20, [0.9, 0.05, 0.05]);
    expect(state().recognition, isA<MatchedState>());
    c.read(recognitionControllerProvider.notifier).setTarget('kha');
    expect(state().target, 'kha');
    expect(state().recognition, isA<NoHandState>());
    await play(20, 23, [0.9, 0.05, 0.05]);
    expect(state().recognition, isA<TrackingState>());
  });

  test('frames are dropped while one is being classified', () async {
    classifier.gate = Completer();
    for (var i = 0; i < 5; i++) {
      source.send(at(i));
      await pumpEventQueue();
    }
    expect(classifier.seen, hasLength(1));
    classifier.gate!.complete();
    classifier.gate = null;
    await pumpEventQueue();
    source.send(at(5));
    await pumpEventQueue();
    expect(classifier.seen, hasLength(2));
  });

  test('mirrors x only for a left-handed learner', () async {
    await play(0, 1, [0.1, 0.1, 0.8]);
    final right = classifier.seen.single;
    c = make(hand: Hand.left);
    c.read(recognitionControllerProvider.notifier).setTarget('ka');
    await play(0, 1, [0.1, 0.1, 0.8]);
    final left = classifier.seen.single;
    expect(left[8 * 3], closeTo(-right[8 * 3], 1e-9));
    expect(left[8 * 3 + 1], closeTo(right[8 * 3 + 1], 1e-9));
  });

  test('a refused camera is reported; retry asks again', () async {
    c = make(camera: _Source(CameraStart.permanentlyDenied));
    await pumpEventQueue();
    expect(state().camera, CameraStatus.permanentlyDenied);
    source.result = CameraStart.ok;
    await c.read(recognitionControllerProvider.notifier).retryCamera();
    expect(state().camera, CameraStatus.ready);
    expect(source.starts, 2);
  });

  test('the camera is released when the screen goes away', () async {
    await pumpEventQueue();
    c.dispose();
    await pumpEventQueue();
    expect(source.stops, greaterThanOrEqualTo(1));
  });
}
