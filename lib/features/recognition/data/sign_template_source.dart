import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entities/hand_frame.dart';
import 'fake/recognition_fixtures.dart';

/// Loads reference templates (recognition.md): a greeting's from
/// `assets/ml/templates/greetings/<signId>.json`, and the movement letters'
/// (motion features v1, from NSL23) from
/// `assets/ml/templates/letters/<slug>.json`.
class SignTemplateSource {
  SignTemplateSource([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  static const root = 'assets/ml/templates/greetings/';
  static const lettersRoot = 'assets/ml/templates/letters/';

  final AssetBundle _bundle;

  /// The template, or null when this sign has none yet.
  Future<SignTemplate?> load(String signId) async {
    final String raw;
    try {
      raw = await _bundle.loadString('$root$signId.json');
    } catch (_) {
      // No such asset (a FlutterError from rootBundle): no templates yet.
      return null;
    }
    return RecognitionFixtures.parseTemplate(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  /// Every bundled movement-letter template, by slug.
  Future<Map<String, SignTemplate>> loadLetters() async {
    final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
    final out = <String, SignTemplate>{};
    for (final path in manifest.listAssets()) {
      if (!path.startsWith(lettersRoot) || !path.endsWith('.json')) continue;
      final t = RecognitionFixtures.parseTemplate(
        jsonDecode(await _bundle.loadString(path)) as Map<String, dynamic>,
      );
      if (t.motion != null) out[t.signId] = t;
    }
    return out;
  }
}
