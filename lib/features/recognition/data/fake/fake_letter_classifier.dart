import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/letter_classifier.dart';
import 'synthetic_hands.dart';

/// Nearest-prototype classifier over the synthetic letter handshapes: close
/// enough to a model's behaviour (steady, confident on a held letter;
/// uncertain mid-change) to drive the real smoothing and states. Used by
/// tests, the debug gallery and `USE_FAKE_CAMERA` runs.
class FakeLetterClassifier implements LetterClassifier {
  FakeLetterClassifier({
    this.temperature = 0.05,
    this.config = const ClassifierConfig(threshold: 0.7, window: 8),
  });

  /// Softmax temperature over squared distances: lower = more confident.
  final double temperature;

  @override
  final ClassifierConfig config;

  /// The synthetic letters (keyed by slug, like the real labels) + `_other`.
  @override
  late final List<ClassLabel> labels = [
    for (final MapEntry(key: glyph, value: slug)
        in SyntheticHands.letterSlugs.entries)
      ClassLabel(slug, glyph),
    const ClassLabel(ClassLabel.otherKey, null),
  ];

  late final List<Float64List> _prototypes = [
    for (final glyph in SyntheticHands.letterSlugs.keys)
      SyntheticHands.letterFeatures(glyph),
  ];

  /// Score of `_other` before the softmax (a far-off hand ends up there).
  static const double _otherScore = -40;

  @override
  Future<void> load() async {}

  @override
  Future<Float32List> predict(Float64List features) async {
    final scores = <double>[
      for (final proto in _prototypes)
        -_distance2(proto, features) / temperature,
      _otherScore,
    ];
    final best = scores.reduce(math.max);
    final exps = [for (final s in scores) math.exp(s - best)];
    final sum = exps.reduce((a, b) => a + b);
    return Float32List.fromList([for (final e in exps) e / sum]);
  }

  static double _distance2(Float64List a, Float64List b) {
    var d2 = 0.0;
    for (var k = 0; k < a.length; k++) {
      final d = a[k] - b[k];
      d2 += d * d;
    }
    return d2;
  }

  @override
  Future<void> dispose() async {}
}
