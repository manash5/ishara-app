import 'dart:convert';

import 'package:flutter/services.dart';

import 'core/offline/offline_media.dart';
import 'core/services/storage/hive_service.dart';
import 'features/dictionary/data/datasources/sign_local_data_source.dart';
import 'features/learn/data/datasources/path_local_data_source.dart';
import 'features/lesson/data/datasources/lesson_local_data_source.dart';
import 'features/profile/data/datasources/profile_local_data_source.dart';

/// Loads the offline starter pack (`assets/offline_seed/`) into the Hive cache
/// so Learn, the first lessons and the Dictionary work with no backend.
///
/// Only fills keys that are empty: real data fetched from the backend is
/// never overwritten. Every feature's repository is cache-first, so the
/// seeded entries are shown until the backend answers. Signed media URLs are
/// never part of it; the bundled media (`assets/offline_media/`) stands in.
/// Returns the keys it wrote.
Future<List<String>> seedOfflineCache(
  HiveService hive,
  AssetBundle bundle,
  OfflineMedia media,
) async {
  final written = <String>[];
  Future<void> seed(String key, String asset) async {
    if (hive.cache.containsKey(key)) return;
    try {
      await hive.putCache(key, jsonDecode(await bundle.loadString(asset)));
      written.add(key);
    } catch (_) {
      // A missing or broken seed file only costs the offline start.
    }
  }

  await seed(PathLocalDataSource.cacheKey, 'assets/offline_seed/path.json');
  await seed(SignLocalDataSource.cacheKey, 'assets/offline_seed/signs.json');
  await seed(
    ProfileLocalDataSource.cacheKey,
    'assets/offline_seed/profile.json',
  );
  for (final id in media.lessonIds) {
    await seed(
      LessonLocalDataSource.lessonKey(id),
      'assets/offline_seed/lessons/$id.json',
    );
  }
  return written;
}
