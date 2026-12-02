import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:hand_landmarker/hand_landmarker.dart' as mp;
import 'package:permission_handler/permission_handler.dart';

import '../../../core/perf/perf_trace.dart';
import '../domain/entities/hand_frame.dart';
import '../domain/hand_landmark_source.dart';

/// Front camera → MediaPipe Hand Landmarker (`hand_landmarker` plugin, the
/// same `hand_landmarker.task` the model was trained with).
///
/// - Frames go to MediaPipe one at a time: while one is in flight the next
///   camera images are dropped (the plugin itself would queue them). A frame
///   that gets no answer within [_busyTimeout] frees the slot.
/// - The plugin rotates each image by the sensor orientation, so landmarks
///   are for the upright, **un-mirrored** frame — what the model expects.
///   [HandFrame.imageWidth]/[HandFrame.imageHeight] are that upright size.
/// - Exactly one hand → a [HandFrame]; none or two → null.
///
/// Privacy: camera images and landmarks are only handed to MediaPipe and the
/// next stage in memory — never saved, uploaded or logged.
class MediaPipeHandLandmarkSource implements HandLandmarkSource {
  MediaPipeHandLandmarkSource(this._landmarker);

  /// Shared, created once (its `dispose` never frees the native landmarker).
  final mp.HandLandmarkerPlugin _landmarker;

  static const _busyTimeout = Duration(milliseconds: 300);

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
  (double, double)? _pendingSize;
  Future<CameraStart>? _starting;
  bool _sizeLogged = false;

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
    try {
      await camera.startImageStream((image) => _onImage(image, orientation));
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

  void _onImage(CameraImage image, int sensorOrientation) {
    final rx = kPerfTrace ? PerfTracer.instance.imageReceived() : 0;
    final now = _clock.elapsed;
    if (_busy && now - _sentAt < _busyTimeout) {
      if (kPerfTrace) PerfTracer.instance.droppedAtLandmarker();
      return; // drop, never queue
    }
    _busy = true;
    _sentAt = now;
    final upright = sensorOrientation % 180 == 90;
    _pendingSize = upright
        ? (image.height.toDouble(), image.width.toDouble())
        : (image.width.toDouble(), image.height.toDouble());
    if (kPerfTrace) {
      if (!_sizeLogged) {
        _sizeLogged = true;
        PerfTracer.instance.info({
          'res': '${image.width}x${image.height}',
          'format': image.format.group.name,
        });
      }
      PerfTracer.instance.sentToLandmarker(rx);
    }
    try {
      _landmarker.processFrame(image, sensorOrientation);
    } catch (_) {
      _busy = false; // a frame MediaPipe couldn't take: try the next one
    }
  }

  void _onResult(List<mp.Hand> hands) {
    _busy = false;
    final size = _pendingSize;
    if (_frames.isClosed || size == null) return;
    if (hands.length != 1 || hands.first.landmarks.length != 21) {
      if (kPerfTrace) PerfTracer.instance.landmarksReady(hand: false);
      _frames.add(null);
      return;
    }
    final frame = HandFrame(
      landmarks: [
        for (final l in hands.first.landmarks) Landmark(l.x, l.y, l.z),
      ],
      timestamp: _clock.elapsed,
      imageWidth: size.$1,
      imageHeight: size.$2,
    );
    if (kPerfTrace) {
      PerfTracer.instance.landmarksReady(
        hand: true,
        frameKey: frame.timestamp.inMicroseconds,
      );
    }
    _frames.add(frame);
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
