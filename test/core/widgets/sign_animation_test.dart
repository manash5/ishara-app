import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/theme/theme.dart';
import 'package:ishara_app/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pump_themed.dart';

class _MockCacheManager extends Mock implements BaseCacheManager {}

const _url =
    'https://x.supabase.co/storage/v1/object/sign/sign-videos/signs/ka/'
    'animation-0a63fe3693.webp?token=first';

void main() {
  late _MockCacheManager cache;
  late StreamController<FileResponse> files;

  setUp(() {
    cache = _MockCacheManager();
    files = StreamController<FileResponse>();
    // Not awaited: closing a stream nobody listened to never completes.
    addTearDown(() => unawaited(files.close()));
    when(
      () => cache.getFileStream(
        any(),
        key: any(named: 'key'),
        headers: any(named: 'headers'),
        withProgress: any(named: 'withProgress'),
      ),
    ).thenAnswer((_) => files.stream);
  });

  Future<void> pump(
    WidgetTester tester, {
    String? url = _url,
    bool mirror = false,
    double? size = 200,
    ThemeMode mode = ThemeMode.light,
  }) => pumpThemed(
    tester,
    SignAnimation(
      url: url,
      label: 'Animation of the sign for ka',
      size: size,
      mirror: mirror,
      cacheManager: cache,
    ),
    mode: mode,
  );

  test('the cache key is the URL path, so a new token reuses the file', () {
    final next = _url.replaceFirst('token=first', 'token=second');
    expect(SignAnimation.cacheKeyFor(_url), SignAnimation.cacheKeyFor(next));
    expect(
      SignAnimation.cacheKeyFor(_url),
      '/storage/v1/object/sign/sign-videos/signs/ka/animation-0a63fe3693.webp',
    );
  });

  for (final mode in themeModes) {
    testWidgets('no URL: the hand placeholder, labelled ($mode)', (
      tester,
    ) async {
      await pump(tester, url: null, mode: mode);

      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(find.byIcon(IsharaIcons.hand), findsOneWidget);
      expect(
        find.bySemanticsLabel('Animation of the sign for ka'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('loads through the cache by URL path; placeholder meanwhile', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump();

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.imageUrl, _url);
    expect(image.cacheKey, SignAnimation.cacheKeyFor(_url));
    // Still loading (the fake never answers): the placeholder shows.
    expect(find.byIcon(IsharaIcons.hand), findsOneWidget);
    verify(
      () => cache.getFileStream(
        _url,
        key: SignAnimation.cacheKeyFor(_url),
        headers: any(named: 'headers'),
        withProgress: any(named: 'withProgress'),
      ),
    ).called(1);
  });

  testWidgets('a failed load shows the placeholder', (tester) async {
    await pump(tester);
    files.addError(const HttpExceptionWithStatus(404, 'not found'));
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(IsharaIcons.hand), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mirror flips it horizontally', (tester) async {
    await pump(tester, mirror: true);
    final flip = tester.widget<Transform>(
      find.descendant(
        of: find.byType(SignAnimation),
        matching: find.byType(Transform),
      ),
    );
    expect(flip.transform.storage.first, -1);
  });

  testWidgets('not mirrored by default', (tester) async {
    await pump(tester);
    final flip = tester.widget<Transform>(
      find.descendant(
        of: find.byType(SignAnimation),
        matching: find.byType(Transform),
      ),
    );
    expect(flip.transform.storage.first, 1);
  });

  testWidgets('a size makes a square thumbnail', (tester) async {
    await pump(tester, url: null, size: IsharaSizes.signThumb);
    expect(
      tester.getSize(find.byType(SignAnimation)),
      const Size.square(IsharaSizes.signThumb),
    );
  });
}
