import 'package:flutter/services.dart';

import '../domain/entities/hand_frame.dart';

/// Clockwise degrees the device is turned from portrait-up, as Android counts
/// display rotation.
int deviceRotationDegrees(DeviceOrientation orientation) =>
    switch (orientation) {
      DeviceOrientation.portraitUp => 0,
      DeviceOrientation.landscapeLeft => 90,
      DeviceOrientation.portraitDown => 180,
      DeviceOrientation.landscapeRight => 270,
    };

/// Clockwise degrees that turn a raw camera image upright (Android / ML Kit
/// rule): front `sensor + device`, back `sensor − device`.
///
/// The result is upright and **un-mirrored** (the camera's view, as in the
/// training videos). Always one of 0, 90, 180, 270.
int uprightRotation({
  required int sensorOrientation,
  required bool isFrontCamera,
  int deviceRotation = 0,
}) => isFrontCamera
    ? (sensorOrientation + deviceRotation) % 360
    : (sensorOrientation - deviceRotation + 360) % 360;

/// Whether a frame rotated by [rotation] swaps width and height.
bool swapsSides(int rotation) => rotation % 180 == 90;

/// MediaPipe landmarks of the raw [rawWidth]×[rawHeight] image (sent with no
/// rotation) turned clockwise by [rotation] into the upright frame.
///
/// x, y stay normalised 0–1, now to the upright frame. z is rescaled from the
/// raw width to the upright width, so `z · uprightWidth` (the normaliser's
/// pixel depth) equals `z · rawWidth`, MediaPipe's scale.
List<Landmark> toUpright(
  List<Landmark> raw, {
  required int rotation,
  required double rawWidth,
  required double rawHeight,
}) {
  final zScale = swapsSides(rotation) ? rawWidth / rawHeight : 1.0;
  return [
    for (final p in raw)
      switch (rotation) {
        90 => Landmark(1 - p.y, p.x, p.z * zScale),
        180 => Landmark(1 - p.x, 1 - p.y, p.z),
        270 => Landmark(p.y, 1 - p.x, p.z * zScale),
        _ => p,
      },
  ];
}
