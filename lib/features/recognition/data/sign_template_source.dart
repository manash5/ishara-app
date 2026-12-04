import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entities/hand_frame.dart';
import 'fake/recognition_fixtures.dart';

/// Loads the movement letters' reference templates (recognition.md; motion
/// features v1, from NSL23) from `assets/ml/templates/letters/<slug>.json`.
class SignTemplateSource {
  SignTemplateSource([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  static const lettersRoot = 'assets/ml/templates/letters/';

  final AssetBundle _bundle;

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
