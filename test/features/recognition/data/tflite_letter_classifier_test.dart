import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/config/game_rules.dart';
import 'package:ishara_app/features/recognition/data/tflite_letter_classifier.dart';

void main() {
  group('parseConfig', () {
    test('a stricter model threshold is lowered to the app pass mark', () {
      final config = TfliteLetterClassifier.parseConfig(
        '{"threshold": 0.85, "smoothing_window": 8}',
      );
      expect(config.threshold, GameRules.letterPassThreshold);
      expect(config.threshold, 0.75);
      expect(config.window, 8);
    });

    test('a model that ships a lower threshold keeps its own', () {
      final config = TfliteLetterClassifier.parseConfig(
        '{"threshold": 0.6, "smoothing_window": 4}',
      );
      expect(config.threshold, 0.6);
      expect(config.window, 4);
    });
  });
}
