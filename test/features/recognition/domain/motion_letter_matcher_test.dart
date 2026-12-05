import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';
import 'package:ishara_app/features/recognition/domain/landmark_spec.dart';
import 'package:ishara_app/features/recognition/domain/letter_matcher.dart';
import 'package:ishara_app/features/recognition/domain/motion_features.dart';
import 'package:ishara_app/features/recognition/domain/motion_letter_matcher.dart';

void main() {
  const motion = MotionFeatures();
  const frame = Duration(milliseconds: 50);

  /// A synthetic hand (400×400 frame, palm 50 px) at wrist x = 100 + [dx] px;
  /// [bend] moves the fingertips.
  HandFrame hand(Duration t, {double dx = 0, double bend = 0}) {
    const size = 400.0;
    final pts = [
      for (var k = 0; k < kLandmarkCount; k++)
        Landmark(
          (100 + dx + (k % 5) * 6 + (k % 4 == 0 && k > 0 ? bend : 0)) / size,
          (200 - 10 * (k ~/ 4 + 1)) / size,
          0,
        ),
    ];
    pts[kWrist] = Landmark((100 + dx) / size, 200 / size, 0);
    pts[kMiddleMcp] = Landmark((100 + dx) / size, 150 / size, 0);
    return HandFrame(
      landmarks: pts,
      timestamp: t,
      imageWidth: size,
      imageHeight: size,
    );
  }

  /// The letter: the hand sweeps 100 px (2 palm lengths) to the right.
  List<HandFrame> sweep(Duration start, {double bend = 0}) => [
    for (var i = 0; i <= 10; i++)
      hand(start + frame * i, dx: 10.0 * i, bend: bend),
  ];

  SignTemplate template() {
    final frames = [for (final h in sweep(Duration.zero)) motion.frame(h)!];
    final active = motion.activeFrames(frames);
    return SignTemplate(
      signId: 'u',
      recordings: [motion.features(active, pathWeight: 1, zWeight: 0)],
      thresholds: const DtwThresholds(correct: 0.3, almost: 1.0),
      motion: MotionTemplateInfo(
        pathWeight: 1,
        zWeight: 0,
        gate: 0.5,
        amounts: [motion.motionAmount(active)],
      ),
    );
  }

  /// Feeds [hands], then holds the last one still for 1.2 s.
  RecognitionState play(MotionLetterMatcher m, List<HandFrame> hands) {
    late RecognitionState last;
    for (final h in hands) {
      last = m.add(h);
    }
    final end = hands.last;
    for (var i = 1; i <= 24; i++) {
      last = m.add(
        HandFrame(
          landmarks: end.landmarks,
          timestamp: end.timestamp + frame * i,
          imageWidth: end.imageWidth,
          imageHeight: end.imageHeight,
        ),
      );
      if (last is MatchedState) break;
    }
    return last;
  }

  test('no hand', () {
    expect(
      MotionLetterMatcher(template: template()).add(null),
      isA<NoHandState>(),
    );
  });

  test('doing the movement, then holding: matched (and it stays)', () {
    final m = MotionLetterMatcher(template: template());
    expect(play(m, sweep(Duration.zero)), isA<MatchedState>());
    expect(m.lastOutcome, RecognitionOutcome.correct);
    expect(m.add(null), isA<MatchedState>());
    m.reset();
    expect(m.add(null), isA<NoHandState>());
  });

  /// [template] with thresholds that put the exact sweep (DTW distance 0)
  /// at a chosen score: 100 − 50·(0 − correct)/(almost − correct).
  SignTemplate scoredAt({required double correct, required double almost}) {
    final t = template();
    return SignTemplate(
      signId: t.signId,
      recordings: t.recordings,
      thresholds: DtwThresholds(correct: correct, almost: almost),
      motion: t.motion,
    );
  }

  test('a score of 70 or more passes (between correct and almost)', () {
    // Score 75: past `correct`, which used to be only "almost".
    final m = MotionLetterMatcher(
      template: scoredAt(correct: -0.5, almost: 0.5),
    );
    expect(play(m, sweep(Duration.zero)), isA<MatchedState>());
    expect(m.lastOutcome, RecognitionOutcome.correct);
  });

  test('a score below 70 is still almost', () {
    // Score 60.
    final m = MotionLetterMatcher(
      template: scoredAt(correct: -1, almost: 0.25),
    );
    expect(play(m, sweep(Duration.zero)), isA<AlmostState>());
    expect(m.lastOutcome, RecognitionOutcome.almost);
  });

  test('before the movement: "keep going" (tracking)', () {
    final m = MotionLetterMatcher(template: template());
    expect(m.add(hand(Duration.zero)), isA<TrackingState>());
  });

  test('a different movement is not matched', () {
    final m = MotionLetterMatcher(template: template());
    // Same path, but the fingers bend a lot on the way.
    final other = [
      for (var i = 0; i <= 10; i++)
        hand(frame * i, dx: 10.0 * i, bend: 6.0 * i),
    ];
    expect(play(m, other), isNot(isA<MatchedState>()));
    expect(m.lastOutcome, isNot(RecognitionOutcome.correct));
  });

  test('the right shape without the movement is only almost', () {
    final still = [for (var i = 0; i < 5; i++) motion.frame(hand(frame * i))!];
    final m = MotionLetterMatcher(
      template: SignTemplate(
        signId: 'u',
        recordings: [motion.features(still, pathWeight: 1, zWeight: 0)],
        thresholds: const DtwThresholds(correct: 0.3, almost: 1.0),
        // The template moved (amount 1); holding still moves 0.
        motion: const MotionTemplateInfo(
          pathWeight: 1,
          zWeight: 0,
          gate: 0.5,
          amounts: [1],
        ),
      ),
    );
    RecognitionState last = const NoHandState();
    for (var i = 0; i <= 90 && m.lastOutcome == null; i++) {
      last = m.add(hand(frame * i)); // 4.5 s: the recorder times out
    }
    expect(m.lastOutcome, RecognitionOutcome.almost);
    expect(last, isA<AlmostState>());
  });

  test('score: 100 at correct, 50 at almost, 0 at twice almost', () {
    const t = DtwThresholds(correct: 1, almost: 2);
    expect(MotionLetterMatcher.scoreOf(0.5, t), 100);
    expect(MotionLetterMatcher.scoreOf(2, t), 50);
    expect(MotionLetterMatcher.scoreOf(3, t), closeTo(25, 1e-9));
    expect(MotionLetterMatcher.scoreOf(5, t), 0);
  });

  test('a template without motion info is rejected', () {
    expect(
      () => MotionLetterMatcher(
        template: const SignTemplate(
          signId: 'x',
          recordings: [],
          thresholds: DtwThresholds(correct: 1, almost: 2),
        ),
      ),
      throwsA(isA<AssertionError>()),
    );
  });
}
