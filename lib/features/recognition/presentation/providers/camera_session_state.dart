import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/hand_frame.dart';
import '../../domain/hand_landmark_source.dart';

/// What the camera sees right now, for the status chip.
enum HandStatus {
  /// No single hand in view (none, two, or out of frame).
  noHand,

  /// A hand is visible.
  handDetected,

  /// The learner is holding a sign / letter steady.
  holding,
}

/// Debug-only performance readout (recognition.md: fps / latency overlay).
@immutable
class RecognitionStats {
  const RecognitionStats({this.fps = 0, this.latencyMs = 0});

  /// Frames processed per second.
  final double fps;

  /// Processing time of the last frame.
  final double latencyMs;
}

/// The 21 landmarks as 0–1 points for `CameraFeed` / `HandLandmarkPainter`.
/// They live in memory only (privacy rule).
List<Offset> overlayPoints(HandFrame frame) => [
  for (final l in frame.landmarks) Offset(l.x, l.y),
];

/// Shared frame timing for [RecognitionStats].
class StatsMeter {
  Duration? _lastFrame;
  double _fps = 0;

  RecognitionStats record(Duration timestamp, Duration processing) {
    final last = _lastFrame;
    _lastFrame = timestamp;
    if (last != null && timestamp > last) {
      final instant = 1e6 / (timestamp - last).inMicroseconds;
      // Smoothed so the readout doesn't flicker.
      _fps = _fps == 0 ? instant : _fps * 0.9 + instant * 0.1;
    }
    return RecognitionStats(
      fps: _fps,
      latencyMs: processing.inMicroseconds / 1000,
    );
  }
}

/// Where the camera is, for the camera screens' designed states.
enum CameraStatus {
  starting,
  ready,

  /// Asked and refused: explain, and offer to ask again.
  permissionDenied,

  /// "Don't ask again": explain, and offer the system settings.
  permanentlyDenied,

  /// No front camera or it failed to open.
  unavailable;

  static CameraStatus of(CameraStart start) => switch (start) {
    CameraStart.ok => ready,
    CameraStart.permissionDenied => permissionDenied,
    CameraStart.permanentlyDenied => permanentlyDenied,
    CameraStart.unavailable => unavailable,
  };
}

/// Opens a session's camera and follows the app lifecycle: the camera is
/// released when the app is paused (background) and reopened on resume, and
/// released for good when the session ends ([dispose]).
class CameraLifecycle {
  CameraLifecycle(this.source, {required this.onStatus});

  final HandLandmarkSource source;
  final void Function(CameraStatus status) onStatus;
  AppLifecycleListener? _listener;
  bool _disposed = false;

  /// Starts the camera now and watches the app lifecycle.
  void attach() {
    _listener = AppLifecycleListener(
      onPause: () => unawaited(source.stop()),
      onResume: () => unawaited(start()),
    );
    unawaited(start());
  }

  /// (Re)opens the camera, e.g. after the learner allowed it.
  Future<void> start() async {
    final result = await source.start();
    if (!_disposed) onStatus(CameraStatus.of(result));
  }

  Future<void> dispose() async {
    _disposed = true;
    _listener?.dispose();
    await source.stop();
  }
}
