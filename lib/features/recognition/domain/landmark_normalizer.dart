import 'dart:math' as math;
import 'dart:typed_data';

import 'entities/hand_frame.dart';
import 'landmark_spec.dart';

/// Normalisation spec v1 ([kLandmarkSpecVersion]; identical to
/// `ishara-systems/ml/src/ishara_ml/normalize.py`, proven by
/// `test/fixtures/landmark_parity.json`, copied from
/// `ishara-systems/ml/fixtures/normaliser_v1.json`):
/// 1. aspect-correct the MediaPipe image landmarks: X = x·width,
///    Y = y·height, Z = z·width (pixels), so a hand has the same shape in a
///    16:9, 9:16 or 4:3 frame;
/// 2. the wrist (0) moves to the origin;
/// 3. everything is divided by the **2-D** (X, Y) wrist → middle-finger MCP
///    (9) distance, so hand size and camera distance don't matter; below
///    [kMinScale] (or with non-finite values / no frame size) there is no
///    usable hand and the frame is skipped (`null`);
/// 4. x is mirrored when the learner signs with their left hand (the
///    dominant-hand setting — never MediaPipe's handedness label);
/// 5. x, y, z × 21 are flattened into [kFeatureLength] floats.
///
/// Feed the raw, un-mirrored camera frame; only the preview may be mirrored.
class LandmarkNormalizer {
  const LandmarkNormalizer();

  /// Below this 2-D palm length (pixels) a frame has no usable scale.
  static const double kMinScale = 1e-6;

  /// [normalize] for a detected [HandFrame], using its frame size.
  Float64List? normalizeFrame(HandFrame frame, {bool leftHanded = false}) =>
      normalize(
        frame.landmarks,
        imageWidth: frame.imageWidth,
        imageHeight: frame.imageHeight,
        leftHanded: leftHanded,
      );

  /// Spec v1 features, or `null` when the frame has no usable hand scale.
  /// Throws [ArgumentError] for a frame without [kLandmarkCount] landmarks
  /// (a programming error, not a camera condition).
  Float64List? normalize(
    List<Landmark> landmarks, {
    required double imageWidth,
    required double imageHeight,
    bool leftHanded = false,
  }) {
    if (landmarks.length != kLandmarkCount) {
      throw ArgumentError.value(
        landmarks.length,
        'landmarks',
        'expected $kLandmarkCount landmarks',
      );
    }
    if (!(imageWidth > 0) || !(imageHeight > 0)) return null;
    final wrist = landmarks[kWrist];
    final wx = wrist.x * imageWidth;
    final wy = wrist.y * imageHeight;
    final wz = wrist.z * imageWidth;
    final mcp = landmarks[kMiddleMcp];
    final dx = mcp.x * imageWidth - wx;
    final dy = mcp.y * imageHeight - wy;
    final scale = math.sqrt(dx * dx + dy * dy);
    if (!scale.isFinite || scale < kMinScale) return null;
    final mirror = leftHanded ? -1.0 : 1.0;
    final out = Float64List(kFeatureLength);
    for (var i = 0; i < kLandmarkCount; i++) {
      final p = landmarks[i];
      final x = (p.x * imageWidth - wx) / scale * mirror;
      final y = (p.y * imageHeight - wy) / scale;
      final z = (p.z * imageWidth - wz) / scale;
      if (!x.isFinite || !y.isFinite || !z.isFinite) return null;
      out[i * 3] = x;
      out[i * 3 + 1] = y;
      out[i * 3 + 2] = z;
    }
    return out;
  }
}
