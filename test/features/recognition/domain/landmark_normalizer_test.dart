import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/recognition/data/fake/synthetic_hands.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';
import 'package:ishara_app/features/recognition/domain/landmark_normalizer.dart';
import 'package:ishara_app/features/recognition/domain/landmark_spec.dart';

void main() {
  const normalizer = LandmarkNormalizer();
  const w = 1920.0;
  const h = 1080.0;
  final hand = SyntheticHands()
      .frame(SyntheticHands.letterPoses['क']!, time: Duration.zero)
      .landmarks;

  List<double> norm(
    List<Landmark> lm, {
    double width = w,
    double height = h,
    bool left = false,
  }) => normalizer.normalize(
    lm,
    imageWidth: width,
    imageHeight: height,
    leftHanded: left,
  )!;

  List<Landmark> transform(
    List<Landmark> lm, {
    double dx = 0,
    double dy = 0,
    double scale = 1,
    bool mirror = false,
  }) => [
    for (final l in lm)
      Landmark(
        (mirror ? 1 - l.x : l.x) * scale + dx,
        l.y * scale + dy,
        l.z * scale,
      ),
  ];

  void expectClose(List<double> a, List<double> b, [double tol = 1e-9]) {
    expect(a.length, b.length);
    for (var i = 0; i < a.length; i++) {
      expect(a[i], closeTo(b[i], tol), reason: 'feature $i');
    }
  }

  test('63 floats, spec v1', () {
    expect(kLandmarkSpecVersion, 1);
    expect(norm(hand), hasLength(kFeatureLength));
  });

  test('the wrist is the origin and the 2-D palm length is 1', () {
    final f = norm(hand);
    expect(f.sublist(0, 3), [0, 0, 0]);
    final x = f[kMiddleMcp * 3];
    final y = f[kMiddleMcp * 3 + 1];
    expect(math.sqrt(x * x + y * y), closeTo(1, 1e-9));
  });

  test('moving the hand or changing its size changes nothing', () {
    expectClose(
      norm(transform(hand, dx: 0.21, dy: -0.13, scale: 1.7)),
      norm(hand),
    );
  });

  test('the same hand in pixels gives the same features in any frame size', () {
    // Pixel positions of the hand in a 1920×1080 frame…
    final px = [for (final l in hand) (l.x * w + 40, l.y * h - 20, l.z * w)];
    // …seen in frames of other sizes (landmarks are relative to the frame).
    for (final (fw, fh) in const [
      (1080.0, 1920.0),
      (640.0, 480.0),
      (2000.0, 2000.0),
    ]) {
      final lm = [for (final (x, y, z) in px) Landmark(x / fw, y / fh, z / fw)];
      final ref = [for (final (x, y, z) in px) Landmark(x / w, y / h, z / w)];
      expectClose(norm(lm, width: fw, height: fh), norm(ref), 1e-9);
    }
  });

  test('a left hand, mirrored, matches the right-handed features', () {
    final left = transform(hand, mirror: true);
    expectClose(norm(left, left: true), norm(hand));
    // Without the left-hand flag only x flips.
    final unflagged = norm(left);
    final right = norm(hand);
    expect(unflagged[8 * 3], closeTo(-right[8 * 3], 1e-9));
    expect(unflagged[8 * 3 + 1], closeTo(right[8 * 3 + 1], 1e-9));
  });

  test('no usable scale gives null; a wrong landmark count throws', () {
    expect(
      () => normalizer.normalize(
        hand.sublist(0, 20),
        imageWidth: w,
        imageHeight: h,
      ),
      throwsArgumentError,
    );
    // Every point identical.
    expect(
      normalizer.normalize(
        List.filled(kLandmarkCount, const Landmark(0.5, 0.5, 0)),
        imageWidth: w,
        imageHeight: h,
      ),
      isNull,
    );
    // The middle MCP differs from the wrist only in depth: the 2-D scale is 0.
    final zOnly = [...hand];
    zOnly[kMiddleMcp] = Landmark(
      hand[kWrist].x,
      hand[kWrist].y,
      hand[kWrist].z - 0.05,
    );
    expect(normalizer.normalize(zOnly, imageWidth: w, imageHeight: h), isNull);
    // No frame size or non-finite values.
    expect(normalizer.normalize(hand, imageWidth: 0, imageHeight: h), isNull);
    final nan = [...hand]..[5] = const Landmark(double.nan, 0.5, 0);
    expect(normalizer.normalize(nan, imageWidth: w, imageHeight: h), isNull);
  });

  test('normalizeFrame uses the frame size', () {
    final frame = HandFrame(
      landmarks: hand,
      timestamp: Duration.zero,
      imageWidth: w,
      imageHeight: h,
    );
    expectClose(normalizer.normalizeFrame(frame)!, norm(hand));
  });

  test('parity with ishara-systems (real NSL23 hands, normaliser_v1.json)', () {
    final json = jsonDecode(
      File('test/fixtures/landmark_parity.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(json['landmark_spec_version'], kLandmarkSpecVersion);
    final tolerance = (json['tolerance'] as num).toDouble();
    final cases = (json['cases'] as List).cast<Map<String, dynamic>>();
    expect(
      cases.where((c) => c['synthetic'] == false).length,
      greaterThanOrEqualTo(20),
    );
    for (final c in cases) {
      final landmarks = [
        for (final l in c['landmarks'] as List)
          Landmark(
            ((l as List)[0] as num).toDouble(),
            (l[1] as num).toDouble(),
            (l[2] as num).toDouble(),
          ),
      ];
      final out = normalizer.normalize(
        landmarks,
        imageWidth: (c['width'] as num).toDouble(),
        imageHeight: (c['height'] as num).toDouble(),
        leftHanded: c['is_left'] as bool,
      );
      final expected = c['expected'] as List?;
      if (expected == null) {
        expect(out, isNull, reason: 'case ${c['id']}');
        continue;
      }
      expect(out, isNotNull, reason: 'case ${c['id']}');
      for (var i = 0; i < kFeatureLength; i++) {
        expect(
          out![i],
          closeTo((expected[i] as num).toDouble(), tolerance),
          reason: 'case ${c['id']} feature $i',
        );
      }
    }
  });
}
