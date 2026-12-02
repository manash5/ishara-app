import 'package:flutter_test/flutter_test.dart';
import 'package:hand_landmarker/hand_landmarker.dart' as mp;
import 'package:ishara_app/features/recognition/data/recognition_providers.dart';

class _FakeLandmarker implements mp.HandLandmarkerPlugin {
  _FakeLandmarker(this.delegate);
  final mp.HandLandmarkerDelegate delegate;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('uses the GPU delegate when it starts', () {
    final l = createHandLandmarker(create: _FakeLandmarker.new);
    expect((l as _FakeLandmarker).delegate, mp.HandLandmarkerDelegate.gpu);
  });

  test(
    'falls back to the CPU delegate when the GPU one fails (no GLES 3.1)',
    () {
      final tried = <mp.HandLandmarkerDelegate>[];
      final l = createHandLandmarker(
        create: (d) {
          tried.add(d);
          if (d == mp.HandLandmarkerDelegate.gpu) {
            throw Exception('OpenGL ES 3.1 or above is required');
          }
          return _FakeLandmarker(d);
        },
      );
      expect(tried, [
        mp.HandLandmarkerDelegate.gpu,
        mp.HandLandmarkerDelegate.cpu,
      ]);
      expect((l as _FakeLandmarker).delegate, mp.HandLandmarkerDelegate.cpu);
    },
  );
}
