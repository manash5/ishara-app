// Summarises recognition performance logs (`IPERF v1` lines written in
// performance mode, see lib/core/perf/perf_trace.dart) for the thesis:
// H2 = camera-frame-to-feedback latency < 100 ms, H3 = >= 20 fps.
//
//   dart run tool/perf_report.dart perf_s1.log perf_s2.log perf_s3.log > perf_results.md
//
// Reads raw `adb logcat` / `flutter logs` output; every other line is ignored.
import 'dart:io';
import 'dart:math' as math;

const h2TargetMs = 100.0;
const h3TargetFps = 20.0;

/// One frame that reached MediaPipe and got a result (µs timestamps).
class FrameRecord {
  FrameRecord(this.fields);
  final Map<String, int> fields;

  bool get hand => fields['hand'] == 1;
  int get rx => fields['rx']!;
  int get lm => fields['lm']!;
  int? get ui => fields['ui'];
  bool get complete =>
      hand && const ['cls', 'st', 'ui'].every(fields.containsKey);
}

class Session {
  Session(this.name, this.start);
  final String name;
  final Map<String, String> start;
  final info = <String, String>{};
  final frames = <FrameRecord>[];
  Map<String, String>? stop;
  int? startT;
  int? stopT;
}

final _prefix = RegExp(r'IPERF v1 (\w+)(.*)$');

Map<String, String> _pairs(String rest) => {
  for (final m in RegExp(r'(\w+)=(\S+)').allMatches(rest)) m[1]!: m[2]!,
};

/// Sessions (start … stop) in one log. A session without `stop` ends at its
/// last frame.
List<Session> parseLog(String text, {String name = 'log'}) {
  final sessions = <Session>[];
  Session? current;
  for (final line in text.split('\n')) {
    final m = _prefix.firstMatch(line.trimRight());
    if (m == null) continue;
    final kind = m[1]!;
    final pairs = _pairs(m[2]!);
    switch (kind) {
      case 'start':
        current = Session('$name #${sessions.length + 1}', pairs)
          ..startT = int.tryParse(pairs['t'] ?? '');
        sessions.add(current);
      case 'info':
        current?.info.addAll(pairs);
      case 'f':
        final ints = <String, int>{};
        for (final e in pairs.entries) {
          final v = int.tryParse(e.value);
          if (v != null) ints[e.key] = v;
        }
        if (current != null &&
            ints.containsKey('rx') &&
            ints.containsKey('lm')) {
          current.frames.add(FrameRecord(ints));
        }
      case 'stop':
        current
          ?..stop = pairs
          ..stopT = int.tryParse(pairs['t'] ?? '');
        current = null;
    }
  }
  return sessions.where((s) => s.frames.isNotEmpty).toList();
}

/// median / p95 / max (ms) of µs durations; p95 by linear interpolation.
class Stat {
  Stat(List<int> micros) : n = micros.length {
    final ms = micros.map((v) => v / 1000).toList()..sort();
    median = _pct(ms, 50);
    p95 = _pct(ms, 95);
    max = ms.isEmpty ? double.nan : ms.last;
  }
  final int n;
  late final double median;
  late final double p95;
  late final double max;

  static double _pct(List<double> sorted, double p) {
    if (sorted.isEmpty) return double.nan;
    final r = (sorted.length - 1) * p / 100;
    final lo = r.floor();
    final hi = math.min(lo + 1, sorted.length - 1);
    return sorted[lo] + (sorted[hi] - sorted[lo]) * (r - lo);
  }
}

class Summary {
  Summary(this.label, List<Session> sessions) {
    final all = [for (final s in sessions) ...s.frames];
    final full = all.where((f) => f.complete).toList();
    int d(FrameRecord f, String a, String b) => f.fields[b]! - f.fields[a]!;
    stages = {
      'Camera → landmarks (MediaPipe)': Stat([
        for (final f in full) d(f, 'rx', 'lm'),
      ]),
      'Landmarks → letter (normaliser + TFLite)': Stat([
        for (final f in full) d(f, 'lm', 'cls'),
      ]),
      'Letter → UI state (smoothing)': Stat([
        for (final f in full) d(f, 'cls', 'st'),
      ]),
      'UI state → on screen (frame drawn)': Stat([
        for (final f in full) d(f, 'st', 'ui'),
      ]),
    };
    // MediaPipe's time over every frame, with or without a hand.
    landmarksAll = Stat([for (final f in all) d(f, 'rx', 'lm')]);
    total = Stat([for (final f in full) d(f, 'rx', 'ui')]);
    results = all.length;
    shown = full.length;
    handShare = all.isEmpty ? 0 : all.where((f) => f.hand).length / all.length;
    firstHand = Stat([
      for (final s in sessions)
        if (int.tryParse(s.info['first_hand_ms'] ?? '') case final ms?)
          ms * 1000,
    ]);

    // FPS: MediaPipe results per whole second of each session (the first and
    // last partial seconds dropped), pooled over sessions.
    final perSecond = <int>[];
    var seconds = 0.0;
    var received = 0;
    for (final s in sessions) {
      final times = [for (final f in s.frames) f.lm]..sort();
      if (times.length < 2) continue;
      final t0 = times.first;
      final buckets = <int, int>{};
      for (final t in times) {
        buckets.update((t - t0) ~/ 1000000, (c) => c + 1, ifAbsent: () => 1);
      }
      final last = (times.last - t0) ~/ 1000000;
      for (var i = 1; i < last; i++) {
        perSecond.add(buckets[i] ?? 0);
      }
      final span = ((s.stopT ?? times.last) - (s.startT ?? t0)) / 1e6;
      seconds += span;
      received += int.tryParse(s.stop?['received'] ?? '') ?? 0;
      dropMp += int.tryParse(s.stop?['drop_mp'] ?? '') ?? 0;
      dropCls += int.tryParse(s.stop?['drop_cls'] ?? '') ?? 0;
    }
    fpsAvg = perSecond.isEmpty
        ? double.nan
        : perSecond.reduce((a, b) => a + b) / perSecond.length;
    fpsMin = perSecond.isEmpty
        ? double.nan
        : perSecond.reduce(math.min).toDouble();
    duration = seconds;
    cameraFps = seconds > 0 && received > 0 ? received / seconds : double.nan;
  }

  final String label;
  late final Map<String, Stat> stages;
  late final Stat landmarksAll;
  late final Stat total;
  late final int results;
  late final int shown;
  late final double handShare;

  /// Camera start → first detected hand (median over sessions).
  late final Stat firstHand;
  late final double fpsAvg;
  late final double fpsMin;
  late final double duration;
  late final double cameraFps;
  int dropMp = 0;
  int dropCls = 0;

  bool get h2Median => total.median < h2TargetMs;
  bool get h2P95 => total.p95 < h2TargetMs;
  bool get h3 => fpsAvg >= h3TargetFps;
}

String _ms(double v) => v.isNaN ? '–' : v.toStringAsFixed(1);
String _f(double v) => v.isNaN ? '–' : v.toStringAsFixed(1);

String markdown(List<Summary> summaries, Map<String, String> device) {
  final b = StringBuffer()
    ..writeln('# Recognition performance (H2, H3)')
    ..writeln();
  if (device.isNotEmpty) {
    for (final e in device.entries) {
      b.writeln('- ${e.key}: ${e.value}');
    }
    b.writeln();
  }
  final all = summaries.last;
  b
    ..writeln('## Result')
    ..writeln()
    ..writeln(
      all.total.n == 0
          ? '- **H2 (< ${h2TargetMs.toStringAsFixed(0)} ms camera frame → feedback on screen):** '
                'not measured — no frames with a hand reached the screen.'
          : '- **H2 (< ${h2TargetMs.toStringAsFixed(0)} ms camera frame → feedback on screen):** '
                'median ${_ms(all.total.median)} ms, p95 ${_ms(all.total.p95)} ms '
                '(${all.total.n} frames) → ${all.h2Median ? 'met' : 'not met'} at the median, '
                '${all.h2P95 ? 'met' : 'not met'} at p95.',
    )
    ..writeln(
      '- **H3 (≥ ${h3TargetFps.toStringAsFixed(0)} fps processing):** average ${_f(all.fpsAvg)} fps, '
      'slowest second ${_f(all.fpsMin)} fps → ${all.h3 ? 'met' : 'not met'}.',
    )
    ..writeln()
    ..writeln('## Latency per stage (ms, frames with a hand, all sessions)')
    ..writeln()
    ..writeln('| Stage | Median | p95 | Max |')
    ..writeln('|---|---:|---:|---:|');
  for (final e in all.stages.entries) {
    b.writeln(
      '| ${e.key} | ${_ms(e.value.median)} | ${_ms(e.value.p95)} | ${_ms(e.value.max)} |',
    );
  }
  b
    ..writeln(
      '| Camera → landmarks, all frames (with or without a hand) | '
      '${_ms(all.landmarksAll.median)} | ${_ms(all.landmarksAll.p95)} | '
      '${_ms(all.landmarksAll.max)} |',
    )
    ..writeln(
      '| **Total: camera frame → on screen** | **${_ms(all.total.median)}** | '
      '**${_ms(all.total.p95)}** | **${_ms(all.total.max)}** |',
    )
    ..writeln()
    ..writeln('## Per session')
    ..writeln()
    ..writeln(
      '| Session | Duration (s) | Results | With hand | Avg fps | Min fps | Camera fps | '
      'Total median (ms) | Total p95 (ms) | Dropped (MediaPipe / classifier) | '
      'First hand (ms) |',
    )
    ..writeln('|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|');
  for (final s in summaries) {
    b.writeln(
      '| ${s.label} | ${s.duration.toStringAsFixed(0)} | ${s.results} | '
      '${(s.handShare * 100).toStringAsFixed(0)} % | ${_f(s.fpsAvg)} | ${_f(s.fpsMin)} | '
      '${_f(s.cameraFps)} | ${_ms(s.total.median)} | ${_ms(s.total.p95)} | '
      '${s.dropMp} / ${s.dropCls} | ${_ms(s.firstHand.median)} |',
    );
  }
  b
    ..writeln()
    ..writeln(
      'Latency runs from the moment a camera image reaches the app (Dart) to the '
      'drawn frame that shows its result; the sensor-to-app delay of the camera '
      'stack itself is not included. FPS = MediaPipe results per whole second '
      '(first and last partial seconds left out). Camera images that arrive while '
      'the previous one is still being processed are dropped (never queued). '
      'First hand = camera start → first frame with a detected hand '
      '(median over sessions in the "All" row).',
    );
  return b.toString();
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: dart run tool/perf_report.dart <log> [<log> ...]');
    exit(64);
  }
  final summaries = <Summary>[];
  final sessions = <Session>[];
  final device = <String, String>{};
  for (final path in args) {
    final found = parseLog(
      File(path).readAsStringSync(),
      name: File(path).uri.pathSegments.last,
    );
    if (found.isEmpty) stderr.writeln('warning: no IPERF session in $path');
    for (final s in found) {
      sessions.add(s);
      summaries.add(Summary(s.name, [s]));
      device.putIfAbsent('Android', () => s.start['os'] ?? '?');
      device.putIfAbsent(
        'MediaPipe delegate',
        () => s.start['delegate'] ?? '?',
      );
      if (s.info['res'] case final res?) {
        device.putIfAbsent('Camera image', () => res);
      }
    }
  }
  if (sessions.isEmpty) {
    stderr.writeln('no IPERF v1 sessions found');
    exit(1);
  }
  summaries.add(Summary('All', sessions));
  stdout.write(markdown(summaries, device));
}
