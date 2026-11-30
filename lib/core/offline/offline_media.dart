import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'offline_media.g.dart';

/// What the offline starter pack bundles (`assets/offline_seed/manifest.json`,
/// written by ishara-systems `npm run content:offline-seed`): the lessons that
/// can be played with no backend, and the signs whose animation and poster
/// ship inside the app.
class OfflineMedia {
  const OfflineMedia({this.lessonIds = const {}, this.mediaSlugs = const {}});

  static const manifestAsset = 'assets/offline_seed/manifest.json';

  /// Nothing bundled (tests, or a build without the starter pack).
  static const none = OfflineMedia();

  final Set<String> lessonIds;
  final Set<String> mediaSlugs;

  /// Reads the manifest; an app without one gets [none].
  static Future<OfflineMedia> load(AssetBundle bundle) async {
    try {
      final json = jsonDecode(
        await bundle.loadString(manifestAsset),
      ) as Map<String, dynamic>;
      return OfflineMedia(
        lessonIds: {...(json['lessonIds'] as List).cast<String>()},
        mediaSlugs: {...(json['mediaSlugs'] as List).cast<String>()},
      );
    } catch (_) {
      return none;
    }
  }

  /// True when [lessonId] can be played offline (its data and media ship
  /// with the app).
  bool hasLesson(String? lessonId) =>
      lessonId != null && lessonIds.contains(lessonId);

  /// The bundled looping animation of [slug], or null.
  String? animationAsset(String? slug) =>
      slug != null && mediaSlugs.contains(slug)
      ? 'assets/offline_media/$slug/animation.webp'
      : null;

  /// The bundled poster of [slug], or null.
  String? posterAsset(String? slug) => slug != null && mediaSlugs.contains(slug)
      ? 'assets/offline_media/$slug/poster.webp'
      : null;
}

/// The bundled starter pack. `main.dart` overrides it with the loaded
/// manifest; tests get [OfflineMedia.none] unless they override it.
@Riverpod(keepAlive: true)
OfflineMedia offlineMedia(Ref ref) => OfflineMedia.none;
