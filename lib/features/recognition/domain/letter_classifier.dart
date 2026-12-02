import 'dart:typed_data';

/// One classifier output class (`labels.json`): the sign slug ([key], e.g.
/// `ka`, or `_other`) and its glyph (null for `_other`).
class ClassLabel {
  const ClassLabel(this.key, this.glyph);

  final String key;
  final String? glyph;

  /// Not a letter: transitions, rest, random hand shapes.
  static const String otherKey = '_other';

  bool get isLetter => key != otherKey;
}

/// Acceptance settings shipped with the model (`metadata.json`).
class ClassifierConfig {
  const ClassifierConfig({required this.threshold, required this.window});

  /// A letter is matched when its smoothed probability is at least this.
  final double threshold;

  /// Probability vectors averaged by the smoother.
  final int window;
}

/// Classifies one normalised hand (63 floats, spec v1) into probabilities over
/// [labels] (same order as `labels.json`).
///
/// The real implementation runs `assets/models/fingerspell/fingerspell_v1.tflite`
/// on a background isolate; tests use a fake. Loaded once and kept alive.
abstract interface class LetterClassifier {
  /// Loads the model, labels and config. Must complete before [labels],
  /// [config] or [predict] are used.
  Future<void> load();

  List<ClassLabel> get labels;

  ClassifierConfig get config;

  /// Softmax probabilities, one per label.
  Future<Float32List> predict(Float64List features);

  Future<void> dispose();
}
