import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/offline/offline_media.dart';
import 'core/services/storage/hive_service.dart';
import 'offline_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  final hive = await HiveService.init();
  // Offline starter pack: the first lessons, roadmap and dictionary work even
  // when the backend isn't running.
  final media = await OfflineMedia.load(rootBundle);
  await seedOfflineCache(hive, rootBundle, media);
  // Logging out empties the cache: put the starter pack back.
  hive.afterClear = () => seedOfflineCache(hive, rootBundle, media);
  runApp(
    ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hive),
        offlineMediaProvider.overrideWithValue(media),
      ],
      child: const IsharaApp(),
    ),
  );
}

/// Adds the bundled fonts' OFL licences to the app's licence page.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in const [
      ('Plus Jakarta Sans', 'assets/fonts/OFL-PlusJakartaSans.txt'),
      ('Anek Devanagari', 'assets/fonts/OFL-AnekDevanagari.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString(file));
    }
  });
}
