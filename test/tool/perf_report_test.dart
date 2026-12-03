import 'package:flutter_test/flutter_test.dart';

import '../../tool/perf_report.dart';

/// A synthetic session: [seconds] s at [fps] results/s, every 4th frame
/// without a hand; hand frames take [stages] µs per stage.
String session({
  int seconds = 5,
  int fps = 25,
  List<int> stages = const [30000, 3000, 500, 8000],
  int startAt = 0,
}) {
  final b = StringBuffer(
    '12-02 10:00:00.000 I/flutter ( 4242): IPERF v1 start t=$startAt preset=medium '
    'sensor=270 delegate=gpu os=Android_15\n'
    'some unrelated logcat line\n'
    'I/flutter ( 4242): IPERF v1 info res=720x480 format=yuv420\n',
  );
  final step = 1000000 ~/ fps;
  var seq = 0;
  for (var t = startAt; t < startAt + seconds * 1000000; t += step) {
    seq++;
    final lm = t + stages[0];
    if (seq % 4 == 0) {
      b.writeln('I/flutter: IPERF v1 f seq=$seq rx=$t lm=$lm hand=0');
      continue;
    }
    final cls = lm + stages[1];
    final st = cls + stages[2];
    final ui = st + stages[3];
    b.writeln(
      'I/flutter: IPERF v1 f seq=$seq rx=$t lm=$lm cls=$cls st=$st ui=$ui hand=1',
    );
  }
  b.writeln(
    'I/flutter: IPERF v1 stop t=${startAt + seconds * 1000000} received=${seconds * 30} '
    'sent=$seq results=$seq drop_mp=${seconds * 30 - seq} drop_cls=2 skipped=0',
  );
  return b.toString();
}

void main() {
  test('parses sessions and ignores other lines', () {
    final sessions = parseLog(
      '${session()}noise\n${session(startAt: 9000000)}',
    );
    expect(sessions, hasLength(2));
    expect(sessions.first.info['res'], '720x480');
    expect(sessions.first.frames, hasLength(125));
    expect(sessions.first.frames.where((f) => f.complete), hasLength(94));
  });

  test('first hand: median over sessions, missing sessions skipped', () {
    String withFirst(int ms, int at) => session(startAt: at).replaceFirst(
      'format=yuv420',
      'format=yuv420\nI/flutter: IPERF v1 info first_hand_ms=$ms',
    );
    final s = Summary(
      'all',
      parseLog(
        '${withFirst(400, 0)}${withFirst(1200, 9000000)}'
        '${session(startAt: 18000000)}',
      ),
    );
    expect(s.firstHand.n, 2);
    expect(s.firstHand.median, 800);
    expect(markdown([s], const {}), contains('First hand (ms)'));
  });

  test('stage and total latency: median, p95, max', () {
    final s = Summary('s', parseLog(session()));
    expect(s.stages.values.first.median, 30);
    expect(s.stages.values.last.max, 8);
    expect(s.total.median, closeTo(41.5, 1e-9));
    expect(s.total.p95, closeTo(41.5, 1e-9));
  });

  test('fps per whole second, average and minimum; camera fps', () {
    final s = Summary('s', parseLog(session(seconds: 6, fps: 25)));
    expect(s.fpsAvg, 25);
    expect(s.fpsMin, 25);
    expect(s.cameraFps, closeTo(30, 1e-9));
    expect(s.handShare, closeTo(0.75, 0.01));
  });

  test('verdicts: H2 at median and p95, H3 on the average', () {
    final fast = Summary('fast', parseLog(session()));
    expect(fast.h2Median && fast.h2P95 && fast.h3, isTrue);
    final slow = Summary(
      'slow',
      parseLog(session(fps: 12, stages: const [90000, 5000, 500, 16000])),
    );
    expect(slow.h2Median, isFalse);
    expect(slow.h3, isFalse);
  });

  test('markdown has the thesis tables', () {
    final sessions = parseLog(session());
    final md = markdown(
      [Summary('perf_s1.log #1', sessions), Summary('All', sessions)],
      {'Android': 'Android_15'},
    );
    expect(md, contains('| Stage | Median | p95 | Max |'));
    expect(md, contains('**Total: camera frame → on screen**'));
    expect(md, contains('H2 (< 100 ms'));
    expect(md, contains('met at the median'));
    expect(md, contains('| perf_s1.log #1 |'));
  });

  test(
    'no hand frames: H2 reported as not measured; MediaPipe time still shown',
    () {
      final log = session()
          .split('\n')
          .where((l) => !l.contains('hand=1'))
          .join('\n');
      final s = Summary('All', parseLog(log));
      expect(s.total.n, 0);
      expect(s.landmarksAll.median, 30);
      final md = markdown([s], const {});
      expect(md, contains('not measured'));
    },
  );
}
