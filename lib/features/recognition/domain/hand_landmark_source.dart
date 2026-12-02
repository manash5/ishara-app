import 'entities/hand_frame.dart';

/// Why the camera did or didn't start.
enum CameraStart {
  ok,

  /// The learner said no this time (they can be asked again).
  permissionDenied,

  /// The learner said "don't ask again": only system settings can allow it.
  permanentlyDenied,

  /// No front camera, or it failed to open.
  unavailable,
}

/// One hand's 21 landmarks from the front camera, frame by frame.
///
/// The real implementation wraps the `camera` plugin + MediaPipe Hand
/// Landmarker (`data/mediapipe_hand_landmark_source.dart`); tests and the
/// debug gallery use `ScriptedHandLandmarkSource`. Frames are processed one
/// at a time — while one is being processed the next ones are dropped, never
/// queued.
///
/// Privacy: frames and landmarks stay in memory — never saved, uploaded or
/// logged.
abstract interface class HandLandmarkSource {
  /// Opens the camera (asking for permission if needed). Safe to call again
  /// after [stop] (app resumed).
  Future<CameraStart> start();

  /// One event per processed frame: the hand, or null when no single hand is
  /// in view (none, two, or out of frame). Raw, un-mirrored camera
  /// orientation, upright.
  Stream<HandFrame?> frames();

  /// Releases the camera (screen left, app paused). [start] reopens it.
  Future<void> stop();
}
