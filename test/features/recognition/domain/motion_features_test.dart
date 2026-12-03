import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/recognition/data/fake/recognition_fixtures.dart';
import 'package:ishara_app/features/recognition/domain/dtw_matcher.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';
import 'package:ishara_app/features/recognition/domain/landmark_spec.dart';
import 'package:ishara_app/features/recognition/domain/motion_features.dart';

void main() {
  const motion = MotionFeatures();

  /// A synthetic hand in a 400×400 frame: wrist at (100 + dx, 200) px, middle
  /// MCP 50 px above (palm = 50 px).
  HandFrame hand({double dx = 0}) {
    const size = 400.0;
    final pts = [
      for (var k = 0; k < kLandmarkCount; k++)
        Landmark(
          (100 + dx + (k % 5) * 6) / size,
          (200 - 10 * (k ~/ 4 + 1)) / size,
          0,
        ),
    ];
    pts[kWrist] = Landmark((100 + dx) / size, 200 / size, 0);
    pts[kMiddleMcp] = Landmark((100 + dx) / size, 150 / size, 0);
    return HandFrame(
      landmarks: pts,
      timestamp: Duration.zero,
      imageWidth: size,
      imageHeight: size,
    );
  }

  List<MotionFrame> frames(List<HandFrame> hands, {bool left = false}) => [
    for (final h in hands) motion.frame(h, leftHanded: left)!,
  ];

  test('path in palm lengths from the first frame, mirrored when left', () {
    final f = motion.features(frames([hand(), hand(dx: 25), hand(dx: 50)]));
    expect(f.first.length, MotionFeatures.length);
    expect(f[1][kFeatureLength], closeTo(0.5, 1e-12));
    expect(f[2][kFeatureLength], closeTo(1.0, 1e-12));
    final left = motion.features(
      frames([hand(), hand(dx: 25)], left: true),
      leftHanded: true,
    );
    expect(left[1][kFeatureLength], closeTo(-0.5, 1e-12));
  });

  test('holding still has no movement; moving does', () {
    final moving = frames([for (var i = 0; i < 6; i++) hand(dx: 10.0 * i)]);
    final still = frames(List.filled(6, hand(dx: 50)));
    expect(motion.motionAmount(moving), closeTo(1.0, 1e-9));
    expect(motion.motionAmount(still), 0);
  });

  test('active span: drops the still lead-in and most of the final hold', () {
    final seq = frames([
      ...List.filled(6, hand()),
      for (var i = 1; i < 6; i++) hand(dx: 10.0 * i),
      ...List.filled(10, hand(dx: 50)),
    ]);
    expect(motion.activeSpan(motion.movementView(seq)), (5, 14));
  });

  test('bundled movement-letter templates parse (9 letters, 65 floats)', () {
    final files = Directory('assets/ml/templates/letters')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    expect(files, hasLength(9));
    for (final f in files) {
      final t = RecognitionFixtures.parseTemplate(
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
      );
      expect(t.motion, isNotNull, reason: f.path);
      expect(t.motion!.amounts, hasLength(t.recordings.length));
      expect(t.recordings, isNotEmpty);
      expect(t.recordings.first.first, hasLength(MotionFeatures.length));
      expect(t.thresholds.correct, lessThanOrEqualTo(t.thresholds.almost));
    }
  });

  test('parity with ishara-systems (real NSL23 takes, motion_v1.json)', () {
    final json = jsonDecode(
      File('test/fixtures/motion_parity.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(json['landmark_spec_version'], kLandmarkSpecVersion);
    final tol = (json['tolerance'] as num).toDouble();
    final pathWeight = (json['path_weight'] as num).toDouble();
    final zWeight = (json['z_weight'] as num).toDouble();
    final all = <List<Float64List>>[];
    for (final c in (json['cases'] as List).cast<Map<String, dynamic>>()) {
      final left = c['is_left'] as bool;
      final width = (c['width'] as num).toDouble();
      final height = (c['height'] as num).toDouble();
      final seq = [
        for (final f in c['landmarks'] as List)
          motion.frame(
            HandFrame(
              landmarks: [
                for (final l in f as List)
                  Landmark(
                    ((l as List)[0] as num).toDouble(),
                    (l[1] as num).toDouble(),
                    (l[2] as num).toDouble(),
                  ),
              ],
              timestamp: Duration.zero,
              imageWidth: width,
              imageHeight: height,
            ),
            leftHanded: left,
          )!,
      ];
      final span = c['active_span'] as List;
      final (a, b) = motion.activeSpan(
        motion.movementView(seq, leftHanded: left),
      );
      expect([a, b], span, reason: c['slug'] as String);
      expect(
        motion.motionAmount(seq.sublist(a, b)),
        closeTo((c['motion_amount'] as num).toDouble(), tol),
      );
      final out = motion.signFeatures(
        seq,
        leftHanded: left,
        pathWeight: pathWeight,
        zWeight: zWeight,
      );
      final expected = c['features'] as List;
      expect(out.length, expected.length);
      for (var i = 0; i < out.length; i++) {
        final e = expected[i] as List;
        for (var k = 0; k < MotionFeatures.length; k++) {
          expect(out[i][k], closeTo((e[k] as num).toDouble(), tol));
        }
      }
      all.add(out);
    }
    final dtw = json['dtw'] as Map<String, dynamic>;
    expect(
      const DtwMatcher().distance(all[dtw['a'] as int], all[dtw['b'] as int]),
      closeTo((dtw['distance'] as num).toDouble(), tol),
    );
  });
}
