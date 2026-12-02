import 'package:flutter/foundation.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/recognition/data/fake/fake_letter_classifier.dart';
import 'package:ishara_app/features/recognition/data/fake/recognition_fixtures.dart';
import 'package:ishara_app/features/recognition/data/fake/scripted_hand_landmark_source.dart';
import 'package:ishara_app/features/recognition/data/fake/synthetic_hands.dart';
import 'package:ishara_app/features/recognition/data/sign_template_source.dart';
import 'package:ishara_app/features/recognition/domain/entities/hand_frame.dart';
import 'package:ishara_app/features/recognition/domain/hand_landmark_source.dart';
import 'package:ishara_app/features/recognition/domain/landmark_normalizer.dart';

import '../../../helpers/mock_api.dart';

void main() {
  group('checked-in fixtures match the generator', () {
    // `dart run tool/generate_recognition_fixtures.dart` rewrites them.
    for (final MapEntry(key: path, value: content)
        in RecognitionFixtures.all().entries) {
      test(path, () {
        final onDisk = File(path).readAsStringSync().replaceAll('\r\n', '\n');
        expect(onDisk.trimRight(), content.trimRight());
      });
    }
  });

  test('scripted sequences parse back into frames', () {
    final json = jsonDecode(
      File('test/fixtures/landmark_sequences/greeting_correct.json')
          .readAsStringSync(),
    );
    final frames = RecognitionFixtures.parseSequence(json as List);
    expect(frames.first, isNull, reason: 'the hand enters after a moment');
    final hand = frames.whereType<HandFrame>().first;
    expect(hand.landmarks, hasLength(21));
  });

  group('ScriptedHandLandmarkDetector', () {
    Future<void> wait(int ms) =>
        Future<void>.delayed(Duration(milliseconds: ms));

    test('replays the script in order at its fps, looping with rising '
        'timestamps', () async {
      final hands = SyntheticHands();
      final script = <HandFrame?>[
        null,
        hands.frame(SyntheticHands.letterPoses['क']!, time: Duration.zero),
        hands.frame(
          SyntheticHands.letterPoses['म']!,
          time: const Duration(milliseconds: 33),
        ),
      ];
      final source = ScriptedHandLandmarkSource(script, fps: 100);
      final seen = <HandFrame?>[];
      final sub = source.frames().listen(seen.add);
      await wait(120);
      await sub.cancel();
      await source.stop();

      expect(seen.length, greaterThanOrEqualTo(5));
      expect(seen[0], isNull);
      expect(seen[1]!.landmarks, script[1]!.landmarks);
      expect(seen[3], isNull, reason: 'looped back to the start');
      expect(seen[4]!.timestamp, greaterThan(seen[1]!.timestamp));
    });

    test('without looping it ends', () async {
      final source = ScriptedHandLandmarkSource(
        const [null, null],
        fps: 100,
        loop: false,
      );
      final events = await source.frames().toList();
      expect(events, [null, null]);
    });

    test('a refused camera sends no frames', () async {
      final source = ScriptedHandLandmarkSource(const [
        null,
        null,
      ], startResult: CameraStart.permissionDenied);
      expect(await source.start(), CameraStart.permissionDenied);
      expect(await source.frames().toList(), isEmpty);
    });
  });

  group('FakeLetterClassifier', () {
    final classifier = FakeLetterClassifier();

    String topGlyph(List<double> p) {
      var best = 0;
      for (var i = 1; i < p.length; i++) {
        if (p[i] > p[best]) best = i;
      }
      return classifier.labels[best].glyph ?? classifier.labels[best].key;
    }

    test(
      'one probability per label, summing to 1, last label _other',
      () async {
        final p = await classifier.predict(SyntheticHands.letterFeatures('क'));
        expect(p, hasLength(classifier.labels.length));
        expect(p.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-5));
        expect(classifier.labels.last.key, '_other');
        expect(classifier.labels.first.key, 'ka');
      },
    );
    const normalizer = LandmarkNormalizer();

    test(
      'labels each synthetic letter confidently, wherever the hand is',
      () async {
        final hands = SyntheticHands();
        for (final letter in SyntheticHands.letterPoses.keys) {
          final frame = hands.frame(
            SyntheticHands.letterPoses[letter]!,
            time: Duration.zero,
            centerX: 0.35,
            scale: 0.25,
            noise: 0.004,
          );
          final p = await classifier.predict(normalizer.normalizeFrame(frame)!);
          expect(topGlyph(p), letter);
          expect(p.reduce((a, b) => a > b ? a : b), greaterThan(0.7));
        }
      },
    );

    test('a left hand needs the left-hand flag', () async {
      final frame = SyntheticHands().frame(
        SyntheticHands.letterPoses['म']!,
        time: Duration.zero,
      );
      final left = [
        for (final l in frame.landmarks) Landmark(1 - l.x, l.y, l.z),
      ];
      final p = await classifier.predict(
        normalizer.normalize(
          left,
          imageWidth: frame.imageWidth,
          imageHeight: frame.imageHeight,
          leftHanded: true,
        )!,
      );
      expect(topGlyph(p), 'म');
    });
  });

  group('SignTemplateSource', () {
    test('loads a greeting template from the assets', () async {
      final template = await SignTemplateSource(FixtureBundle())
          .load(RecognitionFixtures.greetingSignIds.first);
      expect(template, isNotNull);
      expect(template!.recordings, hasLength(3));
      expect(template.recordings.first.first, hasLength(63));
      expect(
        template.thresholds.correct,
        RecognitionFixtures.thresholds.correct,
      );
    });

    test('a sign without a template is null', () async {
      expect(await SignTemplateSource(_MissingBundle()).load('nope'), isNull);
    });
  });
}

class _MissingBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) =>
      Future.error(FlutterError('Unable to load asset: $key'));

  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      Future.error(FlutterError('Unable to load asset: $key'));
}
