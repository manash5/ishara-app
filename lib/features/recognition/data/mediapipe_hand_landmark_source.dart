import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:hand_landmarker/hand_landmarker.dart' as mp;
import 'package:permission_handler/permission_handler.dart';

import '../../../core/perf/perf_trace.dart';
import 'camera_rotation.dart';
import '../domain/entities/hand_frame.dart';
import '../domain/hand_landmark_source.dart';
import '../domain/landmark_spec.dart';

/// Front camera → MediaPipe Hand Landmarker (`hand_landmarker` plugin, the
/// same `hand_landmarker.task` the model was trained with).
///
/// - Frames go to MediaPipe one at a time: while one is in flight the next
///   camera images are dropped (the plugin itself would queue them). A frame
///   that gets no answer within [_busyTimeout] frees the slot.
/// - Each raw sensor image goes to MediaPipe **unrotated**, so its landmarks
///   are known to be relative to that raw image. We then turn them upright
///   ourselves ([toUpright] by [uprightRotation]): the upright, **un-mirrored**
///   frame the model was trained on. (Passing a rotation to MediaPipe left
///   the landmarks in an unclear frame: the dots missed the hand.)
///   [HandFrame.imageWidth]/[HandFrame.imageHeight] are that upright size.
/// - Exactly one hand → a [HandFrame]; none or two → null.
///
/// Privacy: camera images and landmarks are only handed to MediaPipe and the
/// next stage in memory — never saved, uploaded or logged.
class MediaPipeHandLandmarkSource implements HandLandmarkSource {
  MediaPipeHandLandmarkSource(this._landmarker);

  /// Shared, created once (its `dispose` never frees the native landmarker).
  final mp.HandLandmarkerPlugin _landmarker;

  /// MediaPipe's live-stream mode can skip a frame without answering; this
  /// is how long the slot stays blocked then (was 300 ms: visible stalls).
  static const _busyTimeout = Duration(milliseconds: 120);

  /// Which MediaPipe delegate the shared landmarker started with (`gpu` or
  /// `cpu`), for the performance log.
  static String delegate = 'unknown';

  final _frames = StreamController<HandFrame?>.broadcast();
  final _clock = Stopwatch();

  /// The open camera, for the preview widget (null while stopped).
  final ValueNotifier<CameraController?> controller = ValueNotifier(null);

  StreamSubscription<List<mp.Hand>>? _results;
  bool _busy = false;
  Duration _sentAt = Duration.zero;
  ({int rotation, double width, double height})? _pending;
  Future<CameraStart>? _starting;
  bool _sizeLogged = false;

  /// Debug-only orientation check: of the first [_orientationSample] hand
  /// frames, how many had the middle fingertip above the wrist.
  static const _orientationSample = 30;
  int _orientationSeen = 0;
  int _fingersUp = 0;

  /// Debug-only: whether `first_hand_ms` was logged this camera session.
  bool _firstHandLogged = false;

  @override
  Stream<HandFrame?> frames() => _frames.stream;

  @override
  Future<CameraStart> start() =>
      _starting ??= _start().whenComplete(() => _starting = null);

  Future<CameraStart> _start() async {
    if (controller.value != null) return CameraStart.ok;
    final permission = await Permission.camera.request();
    if (permission.isPermanentlyDenied) return CameraStart.permanentlyDenied;
    if (!permission.isGranted) return CameraStart.permissionDenied;

    final CameraController camera;
    try {
      final cameras = await availableCameras();
      final front = cameras.where(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      if (front.isEmpty) return CameraStart.unavailable;
      camera = CameraController(
        front.first,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await camera.initialize();
    } on CameraException catch (e) {
      return switch (e.code) {
        'CameraAccessDenied' => CameraStart.permissionDenied,
        'CameraAccessDeniedWithoutPrompt' ||
        'CameraAccessRestricted' => CameraStart.permanentlyDenied,
        _ => CameraStart.unavailable,
      };
    }

    _results = _landmarker.landmarkStream.listen(
      _onResult,
      onError: (_) => _busy = false,
    );
    _clock
      ..reset()
      ..start();
    _busy = false;
    final orientation = camera.description.sensorOrientation;
    final front = camera.description.lensDirection == CameraLensDirection.front;
    _orientationSeen = _fingersUp = 0;
    _firstHandLogged = false;
    try {
      await camera.startImageStream(
        (image) => _onImage(
          image,
          uprightRotation(
            sensorOrientation: orientation,
            isFrontCamera: front,
            deviceRotation: deviceRotationDegrees(
              camera.value.deviceOrientation,
            ),
          ),
        ),
      );
    } on CameraException {
      await _release(camera);
      return CameraStart.unavailable;
    }
    controller.value = camera;
    if (kPerfTrace) {
      _sizeLogged = false;
      PerfTracer.instance.start(
        preset: 'medium',
        sensorOrientation: orientation,
        delegate: delegate,
      );
    }
    return CameraStart.ok;
  }

  void _onImage(CameraImage image, int rotation) {
    final rx = kPerfTrace ? PerfTracer.instance.imageReceived() : 0;
    final now = _clock.elapsed;
    if (_busy && now - _sentAt < _busyTimeout) {
      if (kPerfTrace) PerfTracer.instance.droppedAtLandmarker();
      return; // drop, never queue
    }
    _busy = true;
    _sentAt = now;
    _pending = (
      rotation: rotation,
      width: image.width.toDouble(),
      height: image.height.toDouble(),
    );
    if (kPerfTrace) {
      if (!_sizeLogged) {
        _sizeLogged = true;
        PerfTracer.instance.info({
          'res': '${image.width}x${image.height}',
          'format': image.format.group.name,
          'rotation': rotation,
        });
      }
      PerfTracer.instance.sentToLandmarker(rx);
    }
    try {
      _landmarker.processFrame(image, 0); // we rotate the landmarks
    } catch (_) {
      _busy = false; // a frame MediaPipe couldn't take: try the next one
    }
  }

  void _onResult(List<mp.Hand> hands) {
    _busy = false;
    final raw = _pending;
    if (_frames.isClosed || raw == null) return;
    if (hands.length != 1 || hands.first.landmarks.length != 21) {
      if (kPerfTrace) PerfTracer.instance.landmarksReady(hand: false);
      _frames.add(null);
      return;
    }
    final frame = HandFrame(
      landmarks: toUpright(
        [for (final l in hands.first.landmarks) Landmark(l.x, l.y, l.z)],
        rotation: raw.rotation,
        rawWidth: raw.width,
        rawHeight: raw.height,
      ),
      timestamp: _clock.elapsed,
      imageWidth: swapsSides(raw.rotation) ? raw.height : raw.width,
      imageHeight: swapsSides(raw.rotation) ? raw.width : raw.height,
    );
    if (kDebugMode || kPerfTrace) {
      if (!_firstHandLogged) {
        _firstHandLogged = true;
        // Camera start → first detected hand (a duration only).
        PerfTracer.instance.info({
          'first_hand_ms': frame.timestamp.inMilliseconds,
        });
      }
      _checkOrientation(frame);
    }
    if (kPerfTrace) {
      PerfTracer.instance.landmarksReady(
        hand: true,
        frameKey: frame.timestamp.inMicroseconds,
      );
    }
    _frames.add(frame);
  }

  /// Logs once per camera session, as `IPERF v1 info fingers_up=N/30`: hold
  /// an open palm, fingers up, and expect close to 30/30. Near 0/30 means the
  /// hand reaches the model upside down. Only the count is logged — never
  /// landmarks (CLAUDE.md privacy rule).
  void _checkOrientation(HandFrame frame) {
    if (_orientationSeen >= _orientationSample) return;
    _orientationSeen++;
    // Image y grows downwards: fingertip above wrist = smaller y.
    // 12 = middle fingertip.
    if (frame.landmarks[12].y < frame.landmarks[kWrist].y) _fingersUp++;
    if (_orientationSeen == _orientationSample) {
      PerfTracer.instance.info({
        'fingers_up': '$_fingersUp/$_orientationSample',
      });
    }
  }

  @override
  Future<void> stop() async {
    await _starting;
    final camera = controller.value;
    controller.value = null;
    await _results?.cancel();
    _results = null;
    _clock.stop();
    _busy = false;
    if (camera != null) {
      if (kPerfTrace) PerfTracer.instance.stop();
      await _release(camera);
    }
  }

  Future<void> _release(CameraController camera) async {
    try {
      if (camera.value.isStreamingImages) await camera.stopImageStream();
    } on CameraException {
      // Already stopped.
    }
    await camera.dispose();
  }

  /// Stops the camera and closes [frames] (the landmarker stays: shared).
  Future<void> dispose() async {
    await stop();
    await _frames.close();
    controller.dispose();
  }
}
