import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../../core/config/game_rules.dart';
import '../domain/landmark_spec.dart';
import '../domain/letter_classifier.dart';

/// The fingerspelling model (`assets/models/fingerspell/`, ishara-systems ML
/// export): `fingerspell_v1.tflite` runs on a background isolate
/// ([IsolateInterpreter]) so the UI never blocks; `labels.json` gives the
/// output order, `metadata.json` the threshold and smoothing window.
class TfliteLetterClassifier implements LetterClassifier {
  TfliteLetterClassifier({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const dir = 'assets/models/fingerspell';
  static const modelAsset = '$dir/fingerspell_v1.tflite';

  final AssetBundle _bundle;
  Interpreter? _interpreter;
  IsolateInterpreter? _isolate;
  List<ClassLabel>? _labels;
  ClassifierConfig? _config;
  Future<void>? _loading;

  @override
  List<ClassLabel> get labels =>
      _labels ?? (throw StateError('call load() first'));

  @override
  ClassifierConfig get config =>
      _config ?? (throw StateError('call load() first'));

  @override
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final labels = parseLabels(await _bundle.loadString('$dir/labels.json'));
    final config = parseConfig(await _bundle.loadString('$dir/metadata.json'));
    final interpreter = await Interpreter.fromAsset(modelAsset);
    final input = interpreter.getInputTensor(0).shape;
    final output = interpreter.getOutputTensor(0).shape;
    if (input.last != kFeatureLength || output.last != labels.length) {
      interpreter.close();
      throw StateError(
        'model shape $input -> $output does not match $kFeatureLength features / ${labels.length} labels',
      );
    }
    _interpreter = interpreter;
    _isolate = await IsolateInterpreter.create(address: interpreter.address);
    _labels = labels;
    _config = config;
  }

  @override
  Future<Float32List> predict(Float64List features) async {
    final isolate = _isolate;
    if (isolate == null) throw StateError('call load() first');
    final input = [List<double>.of(features)];
    final output = [List<double>.filled(labels.length, 0)];
    await isolate.run(input, output);
    return Float32List.fromList(output.first);
  }

  @override
  Future<void> dispose() async {
    await _isolate?.close();
    _interpreter?.close();
    _isolate = null;
    _interpreter = null;
    _loading = null;
  }

  /// `labels.json`: `[{index, key, glyph}]`, in output order.
  static List<ClassLabel> parseLabels(String json) {
    final list = (jsonDecode(json) as List).cast<Map<String, dynamic>>()
      ..sort((a, b) => (a['index'] as int).compareTo(b['index'] as int));
    for (final (i, l) in list.indexed) {
      if (l['index'] != i) {
        throw const FormatException('labels.json indices must be 0..n-1');
      }
    }
    return [
      for (final l in list)
        ClassLabel(l['key'] as String, l['glyph'] as String?),
    ];
  }

  /// `metadata.json`: `threshold` and `smoothing_window`. The pass mark is
  /// the lower of the model's threshold and [GameRules.letterPassThreshold].
  static ClassifierConfig parseConfig(String json) {
    final m = jsonDecode(json) as Map<String, dynamic>;
    return ClassifierConfig(
      threshold: math.min(
        (m['threshold'] as num).toDouble(),
        GameRules.letterPassThreshold,
      ),
      window: (m['smoothing_window'] as num).toInt(),
    );
  }
}
