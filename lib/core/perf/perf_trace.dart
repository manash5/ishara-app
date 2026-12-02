import 'dart:collection';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Recognition performance mode for the thesis measurements (H2 latency,
/// H3 fps). On only in debug/profile builds started with
/// `--dart-define=PERF_TRACE=true`; in release builds this is a compile-time
/// `false`, so every `if (kPerfTrace)` block — and this tracer with it — is
/// left out of the app.
const bool kPerfTrace = !kReleaseMode && bool.fromEnvironment('PERF_TRACE');

/// Per-frame timestamps through the recognition pipeline, printed as
/// parseable `IPERF v1 …` lines (read with `tool/perf_report.dart`).
///
/// Stages of one frame (µs on a monotonic clock since app start):
/// `rx` camera image reached Dart → `lm` MediaPipe landmarks back →
/// `cls` classifier done → `st` UI state set → `ui` the Flutter frame showing
/// it was drawn. Frames without a hand end at `lm`.
///
/// Privacy: only timestamps, counters and settings are logged — never
/// images or landmarks.
class PerfTracer {
  PerfTracer({
    void Function(String line)? sink,
    int Function()? now,
    void Function(void Function() callback)? afterNextFrame,
  }) : _sink = sink ?? _print,
       _now = now ?? _clockNow,
       _afterNextFrame = afterNextFrame ?? _postFrame;

  static final instance = PerfTracer();

  static final _clock = Stopwatch()..start();
  static int _clockNow() => _clock.elapsedMicroseconds;
  // ignore: avoid_print
  static void _print(String line) => print(line);
  static void _postFrame(void Function() callback) =>
      SchedulerBinding.instance.addPostFrameCallback((_) => callback());

  final void Function(String) _sink;
  final int Function() _now;
  final void Function(void Function()) _afterNextFrame;

  int _seq = 0;
  int? _inFlight;
  final _traces = <int, _Trace>{};
  final _seqByFrame = <int, int>{};
  int _received = 0;
  int _sent = 0;
  int _results = 0;
  int _droppedLandmarker = 0;
  int _droppedClassifier = 0;
  int _skipped = 0;
  int _startedAt = 0;

  /// Recent shown frames, for the live overlay.
  final _shownAt = ListQueue<int>();
  final _recentTotals = ListQueue<int>();

  int now() => _now();

  /// Camera opened: starts a session.
  void start({
    required String preset,
    required int sensorOrientation,
    required String delegate,
  }) {
    _traces.clear();
    _seqByFrame.clear();
    _inFlight = null;
    _received = _sent = _results = 0;
    _droppedLandmarker = _droppedClassifier = _skipped = 0;
    _shownAt.clear();
    _recentTotals.clear();
    _startedAt = _now();
    final os = Platform.operatingSystemVersion.replaceAll(
      RegExp(r'[^A-Za-z0-9._-]+'),
      '_',
    );
    _sink(
      'IPERF v1 start t=$_startedAt preset=$preset sensor=$sensorOrientation '
      'delegate=$delegate os=$os',
    );
  }

  /// A setting worth recording once (e.g. image size, model), as key=value.
  void info(Map<String, Object> values) => _sink(
    'IPERF v1 info ${values.entries.map((e) => '${e.key}=${e.value}').join(' ')}',
  );

  /// A camera image reached Dart; returns its `rx` time.
  int imageReceived() {
    _received++;
    return _now();
  }

  /// The image was dropped: MediaPipe was still busy with the previous one.
  void droppedAtLandmarker() => _droppedLandmarker++;

  /// The image received at [rx] went to MediaPipe.
  void sentToLandmarker(int rx) {
    final seq = ++_seq;
    _sent++;
    _traces[seq] = _Trace(seq, rx);
    _inFlight = seq;
    if (_traces.length > 64) _traces.remove(_traces.keys.first);
  }

  /// MediaPipe answered for the image in flight. With a hand, [frameKey]
  /// (the `HandFrame` timestamp in µs) links the next stages to it.
  void landmarksReady({required bool hand, int? frameKey}) {
    final seq = _inFlight;
    _inFlight = null;
    final trace = seq == null ? null : _traces[seq];
    if (trace == null) return;
    _results++;
    trace.lm = _now();
    if (!hand || frameKey == null) {
      _traces.remove(seq);
      _sink('IPERF v1 f seq=${trace.seq} rx=${trace.rx} lm=${trace.lm} hand=0');
      return;
    }
    _seqByFrame[frameKey] = trace.seq;
    if (_seqByFrame.length > 64) _seqByFrame.remove(_seqByFrame.keys.first);
  }

  _Trace? _trace(int frameKey) {
    final seq = _seqByFrame[frameKey];
    return seq == null ? null : _traces[seq];
  }

  void _forget(int frameKey) {
    final seq = _seqByFrame.remove(frameKey);
    if (seq != null) _traces.remove(seq);
  }

  /// The classifier was still busy: this hand frame was dropped.
  void droppedAtClassifier(int frameKey) {
    _droppedClassifier++;
    _forget(frameKey);
  }

  /// The frame was skipped (no usable hand scale, model not ready, error).
  void skipped(int frameKey) {
    _skipped++;
    _forget(frameKey);
  }

  void classified(int frameKey) => _trace(frameKey)?.cls = _now();

  /// The recognition state for this frame was set; the next drawn frame
  /// shows it.
  void stateSet(int frameKey) {
    final trace = _trace(frameKey);
    if (trace == null) return;
    trace.st = _now();
    _afterNextFrame(() => _shown(frameKey));
  }

  void _shown(int frameKey) {
    final trace = _trace(frameKey);
    if (trace == null) return;
    final ui = trace.ui = _now();
    _forget(frameKey);
    _sink(
      'IPERF v1 f seq=${trace.seq} rx=${trace.rx} lm=${trace.lm} '
      'cls=${trace.cls} st=${trace.st} ui=$ui hand=1',
    );
    _shownAt.addLast(ui);
    while (_shownAt.isNotEmpty && ui - _shownAt.first > 1000000) {
      _shownAt.removeFirst();
    }
    _recentTotals.addLast(ui - trace.rx);
    while (_recentTotals.length > 30) {
      _recentTotals.removeFirst();
    }
  }

  /// Camera closed: ends the session with its counters.
  void stop() {
    _sink(
      'IPERF v1 stop t=${_now()} received=$_received sent=$_sent '
      'results=$_results drop_mp=$_droppedLandmarker '
      'drop_cls=$_droppedClassifier skipped=$_skipped',
    );
    _traces.clear();
    _seqByFrame.clear();
    _inFlight = null;
  }

  /// Hand frames shown in the last second (live overlay).
  int get recentFps => _shownAt.length;

  /// Median camera-to-screen latency of the last 30 shown frames (ms).
  double? get recentLatencyMs {
    if (_recentTotals.isEmpty) return null;
    final sorted = _recentTotals.toList()..sort();
    return sorted[sorted.length ~/ 2] / 1000;
  }
}

class _Trace {
  _Trace(this.seq, this.rx);

  final int seq;
  final int rx;
  int? lm;
  int? cls;
  int? st;
  int? ui;
}
