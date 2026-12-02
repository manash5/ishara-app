import '../../domain/entities/hand_frame.dart';
import '../../domain/hand_landmark_source.dart';

/// Replays scripted frames as if the camera saw them, at [fps], looping.
/// Used by tests, the debug gallery and `USE_FAKE_CAMERA` runs.
class ScriptedHandLandmarkSource implements HandLandmarkSource {
  ScriptedHandLandmarkSource(
    this.script, {
    this.fps = 30,
    this.loop = true,
    this.startResult = CameraStart.ok,
  });

  final List<HandFrame?> script;
  final int fps;
  final bool loop;

  /// What [start] reports (e.g. [CameraStart.permissionDenied] in tests).
  final CameraStart startResult;

  int starts = 0;
  int stops = 0;

  @override
  Future<CameraStart> start() async {
    starts++;
    return startResult;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Stream<HandFrame?> frames() {
    if (script.isEmpty || startResult != CameraStart.ok) {
      return const Stream.empty();
    }
    final period = Duration(microseconds: 1000000 ~/ fps);
    final lap = period * script.length;
    final ticks = Stream<HandFrame?>.periodic(period, (i) {
      final frame = script[i % script.length];
      // Timestamps keep rising across loops, like a real camera clock.
      return frame == null
          ? null
          : HandFrame(
              landmarks: frame.landmarks,
              timestamp: lap * (i ~/ script.length) + frame.timestamp,
              imageWidth: frame.imageWidth,
              imageHeight: frame.imageHeight,
            );
    });
    return loop ? ticks : ticks.take(script.length);
  }
}
