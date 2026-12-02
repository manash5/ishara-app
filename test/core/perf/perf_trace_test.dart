import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/perf/perf_trace.dart';

void main() {
  late List<String> lines;
  late int clock;
  late List<void Function()> nextFrame;
  late PerfTracer t;

  setUp(() {
    lines = [];
    clock = 0;
    nextFrame = [];
    t = PerfTracer(
      sink: lines.add,
      now: () => clock,
      afterNextFrame: nextFrame.add,
    );
    t.start(preset: 'medium', sensorOrientation: 270, delegate: 'gpu');
  });

  void drawFrame() {
    final callbacks = List.of(nextFrame);
    nextFrame.clear();
    for (final c in callbacks) {
      c();
    }
  }

  test('is off unless asked for (and always off in release builds)', () {
    expect(kPerfTrace, isFalse); // tests run without --dart-define=PERF_TRACE
  });

  test('a hand frame: rx → lm → cls → st → ui, one parseable line', () {
    clock = 1000;
    final rx = t.imageReceived();
    t.sentToLandmarker(rx);
    clock = 31000;
    t.landmarksReady(hand: true, frameKey: 777);
    clock = 34000;
    t.classified(777);
    clock = 34500;
    t.stateSet(777);
    expect(
      lines.where((l) => l.contains(' f ')),
      isEmpty,
      reason: 'not drawn yet',
    );
    clock = 45000;
    drawFrame();
    expect(
      lines.last,
      'IPERF v1 f seq=1 rx=1000 lm=31000 cls=34000 st=34500 ui=45000 hand=1',
    );
    expect(t.recentFps, 1);
    expect(t.recentLatencyMs, 44);
  });

  test('a frame without a hand ends at the landmarks', () {
    t.sentToLandmarker(t.imageReceived());
    clock = 20000;
    t.landmarksReady(hand: false);
    expect(lines.last, 'IPERF v1 f seq=1 rx=0 lm=20000 hand=0');
  });

  test('drops and skips are counted, not logged as frames', () {
    t.imageReceived();
    t.droppedAtLandmarker();
    t.sentToLandmarker(t.imageReceived());
    t.landmarksReady(hand: true, frameKey: 1);
    t.droppedAtClassifier(1);
    t.sentToLandmarker(t.imageReceived());
    t.landmarksReady(hand: true, frameKey: 2);
    t.skipped(2);
    t.stateSet(2); // forgotten: nothing scheduled
    drawFrame();
    t.stop();
    expect(lines.where((l) => l.contains(' f ')), isEmpty);
    expect(
      lines.last,
      allOf(
        contains('received=3'),
        contains('sent=2'),
        contains('results=2'),
        contains('drop_mp=1'),
        contains('drop_cls=1'),
        contains('skipped=1'),
      ),
    );
  });

  test('only timestamps, counters and settings — never coordinates', () {
    t.info({'res': '720x480'});
    t.sentToLandmarker(t.imageReceived());
    t.landmarksReady(hand: true, frameKey: 5);
    t.classified(5);
    t.stateSet(5);
    drawFrame();
    t.stop();
    for (final line in lines) {
      expect(line, startsWith('IPERF v1 '));
      expect(line, isNot(contains('"')));
    }
    final frame = lines.singleWhere((l) => l.contains(' f '));
    expect(
      frame,
      matches(RegExp(r'^IPERF v1 f seq=\d+( \w+=\d+)+ hand=[01]$')),
      reason: 'integers only — no coordinates',
    );
    expect(lines.first, contains('delegate=gpu'));
  });
}
