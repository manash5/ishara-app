import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/recognition/data/camera_rotation.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';

void main() {
  group('uprightRotation', () {
    test('portrait uses the sensor orientation', () {
      expect(uprightRotation(sensorOrientation: 270, isFrontCamera: true), 270);
      expect(uprightRotation(sensorOrientation: 90, isFrontCamera: false), 90);
    });

    test('device rotation: front adds, back subtracts', () {
      expect(
        uprightRotation(
          sensorOrientation: 270,
          isFrontCamera: true,
          deviceRotation: 90,
        ),
        0,
      );
      expect(
        uprightRotation(
          sensorOrientation: 90,
          isFrontCamera: false,
          deviceRotation: 90,
        ),
        0,
      );
    });

    test('always a quarter turn in 0..270', () {
      for (final sensor in [0, 90, 180, 270]) {
        for (final device in [0, 90, 180, 270]) {
          for (final front in [true, false]) {
            expect(
              [0, 90, 180, 270],
              contains(
                uprightRotation(
                  sensorOrientation: sensor,
                  isFrontCamera: front,
                  deviceRotation: device,
                ),
              ),
            );
          }
        }
      }
    });
  });

  group('toUpright', () {
    // Raw 640×480 landscape sensor image.
    List<Landmark> up(List<Landmark> raw, int rotation) =>
        toUpright(raw, rotation: rotation, rawWidth: 640, rawHeight: 480);

    // Raw top-left corner after a clockwise turn of the image.
    test('raw top-left corner lands on the right upright corner', () {
      const tl = [Landmark(0, 0, 0)];
      expect(up(tl, 0).single, const Landmark(0, 0, 0));
      expect(up(tl, 90).single, const Landmark(1, 0, 0)); // → top-right
      expect(up(tl, 180).single, const Landmark(1, 1, 0)); // → bottom-right
      expect(up(tl, 270).single, const Landmark(0, 1, 0)); // → bottom-left
    });

    test('a fingers-up hand in a 270° sensor image comes out fingers up', () {
      // Upright: wrist low (y 0.8), fingertip high (y 0.2). In the raw
      // image of a 270° sensor that hand lies sideways: upright (x, y) is
      // raw (1 − y, x), so the wrist is at x 0.2 and the tip at x 0.8.
      const raw = [Landmark(0.2, 0.5, 0), Landmark(0.8, 0.5, 0)];
      final hand = up(raw, 270);
      expect(hand[1].y, lessThan(hand[0].y));
      expect(hand[0].y, closeTo(0.8, 1e-12));
      expect(hand[1].y, closeTo(0.2, 1e-12));
    });

    test('quarter turns keep z in the same pixels', () {
      const raw = [Landmark(0.5, 0.5, -0.1)];
      for (final r in [90, 270]) {
        // Normaliser: Z = z · uprightWidth (480) must equal z · 640.
        expect(up(raw, r).single.z * 480, closeTo(-0.1 * 640, 1e-9));
      }
      expect(up(raw, 180).single.z, -0.1);
    });

    test('four quarter turns are the identity', () {
      const raw = [Landmark(0.12, 0.34, 0.05)];
      var p = raw;
      var (w, h) = (640.0, 480.0);
      for (var i = 0; i < 4; i++) {
        p = toUpright(p, rotation: 90, rawWidth: w, rawHeight: h);
        (w, h) = (h, w);
      }
      expect(p.single.x, closeTo(0.12, 1e-12));
      expect(p.single.y, closeTo(0.34, 1e-12));
      expect(p.single.z, closeTo(0.05, 1e-12));
    });
  });

  test('deviceRotationDegrees follows Android display rotation', () {
    expect(deviceRotationDegrees(DeviceOrientation.portraitUp), 0);
    expect(deviceRotationDegrees(DeviceOrientation.landscapeLeft), 90);
    expect(deviceRotationDegrees(DeviceOrientation.portraitDown), 180);
    expect(deviceRotationDegrees(DeviceOrientation.landscapeRight), 270);
  });

  test('swapsSides only for quarter turns', () {
    expect(swapsSides(90), isTrue);
    expect(swapsSides(270), isTrue);
    expect(swapsSides(0), isFalse);
    expect(swapsSides(180), isFalse);
  });
}
