import 'dart:math' as math;
import 'dart:typed_data';

import 'entities/hand_frame.dart';
import 'landmark_normalizer.dart';
import 'landmark_spec.dart';

/// Motion features spec v1 for letters with movement (आ उ ऊ ए ऐ ओ औ अं अः):
/// identical to `ishara-systems/ml/src/ishara_ml/motion.py`, proven by
/// `test/fixtures/motion_parity.json` (copied from
/// `ishara-systems/ml/fixtures/motion_v1.json`).
///
/// Spec-v1 features put the wrist at the origin in every frame, so they
/// can't see where the hand travels. Here each frame is the 63 spec-v1
/// floats (z × [zWeight]) plus the wrist's path from the first frame, in
/// that frame's palm lengths (x mirrored for left-handed learners) ×
/// [pathWeight] = 65 floats. [activeSpan] and [motionAmount] always use the
/// movement view (path weight 1, z weight 0).
class MotionFeatures {
  const MotionFeatures();

  static const _normalizer = LandmarkNormalizer();

  static const int length = kFeatureLength + 2;

  /// Recorder rules (normalised units = palm lengths).
  static const double moveThreshold = 0.25;
  static const double stillThreshold = 0.08;
  static const int leadFrames = 2;
  static const int tailFrames = 3;

  /// One frame, or null when the hand has no usable scale.
  MotionFrame? frame(HandFrame hand, {bool leftHanded = false}) {
    final shape = _normalizer.normalizeFrame(hand, leftHanded: leftHanded);
    if (shape == null) return null;
    final w = hand.landmarks[kWrist];
    final m = hand.landmarks[kMiddleMcp];
    final wx = w.x * hand.imageWidth;
    final wy = w.y * hand.imageHeight;
    final palm = math.sqrt(
      math.pow(m.x * hand.imageWidth - wx, 2) +
          math.pow(m.y * hand.imageHeight - wy, 2),
    );
    return MotionFrame(shape, wx, wy, palm);
  }

  /// 65 floats per frame: shape + path from `frames.first`.
  List<Float64List> features(
    List<MotionFrame> frames, {
    bool leftHanded = false,
    double pathWeight = 1,
    double zWeight = 1,
  }) {
    if (frames.isEmpty) return const [];
    final first = frames.first;
    final mirror = leftHanded ? -1.0 : 1.0;
    return [
      for (final f in frames)
        Float64List(length)
          ..setAll(0, [
            for (var k = 0; k < kFeatureLength; k++)
              k % 3 == 2 ? f.shape[k] * zWeight : f.shape[k],
          ])
          ..[kFeatureLength] =
              (f.wristX - first.wristX) / first.palm * mirror * pathWeight
          ..[kFeatureLength + 1] =
              (f.wristY - first.wristY) / first.palm * pathWeight,
    ];
  }

  /// Features for finding and measuring movement.
  List<Float64List> movementView(
    List<MotionFrame> frames, {
    bool leftHanded = false,
  }) => features(frames, leftHanded: leftHanded, pathWeight: 1, zWeight: 0);

  /// Mean per-landmark 3-D shape distance + 2-D path distance (if present).
  static double change(Float64List a, Float64List b) {
    var sum = 0.0;
    for (var i = 0; i < kFeatureLength; i += 3) {
      final dx = a[i] - b[i];
      final dy = a[i + 1] - b[i + 1];
      final dz = a[i + 2] - b[i + 2];
      sum += math.sqrt(dx * dx + dy * dy + dz * dz);
    }
    var c = sum / kLandmarkCount;
    if (a.length > kFeatureLength && b.length > kFeatureLength) {
      final dx = a[kFeatureLength] - b[kFeatureLength];
      final dy = a[kFeatureLength + 1] - b[kFeatureLength + 1];
      c += math.sqrt(dx * dx + dy * dy);
    }
    return c;
  }

  /// [start, end) of the sign: from just before the first movement to just
  /// after the final hold begins.
  (int, int) activeSpan(List<Float64List> seq) {
    final n = seq.length;
    if (n == 0) return (0, 0);
    int? moved;
    for (var i = 1; i < n; i++) {
      if (change(seq[0], seq[i]) > moveThreshold) {
        moved = i;
        break;
      }
    }
    if (moved == null) return (0, n);
    var anchor = 0;
    for (var i = 1; i < n; i++) {
      if (change(seq[anchor], seq[i]) > stillThreshold) anchor = i;
    }
    final start = math.max(0, moved - leadFrames);
    final end = math.min(n, math.max(anchor, moved) + tailFrames + 1);
    return (start, end);
  }

  /// The frames of a recording's active part.
  List<MotionFrame> activeFrames(List<MotionFrame> frames) {
    final (a, b) = activeSpan(movementView(frames));
    return frames.sublist(a, b);
  }

  /// Total movement: the sum of [change] between neighbouring frames.
  double motionAmount(List<MotionFrame> frames) {
    final view = movementView(frames);
    var sum = 0.0;
    for (var i = 1; i < view.length; i++) {
      sum += change(view[i - 1], view[i]);
    }
    return sum;
  }

  /// The active part of a recording as DTW features.
  List<Float64List> signFeatures(
    List<MotionFrame> frames, {
    bool leftHanded = false,
    double pathWeight = 1,
    double zWeight = 1,
  }) => features(
    activeFrames(frames),
    leftHanded: leftHanded,
    pathWeight: pathWeight,
    zWeight: zWeight,
  );
}

/// One frame: spec-v1 shape (63), wrist in pixels, 2-D palm length in pixels.
/// In memory only (CLAUDE.md privacy rule).
class MotionFrame {
  const MotionFrame(this.shape, this.wristX, this.wristY, this.palm);

  final Float64List shape;
  final double wristX;
  final double wristY;
  final double palm;
}
