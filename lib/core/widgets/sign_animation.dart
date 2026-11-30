import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// A sign's illustrated hand animation (animated WebP) or poster, from a
/// signed URL.
///
/// Signed URLs carry a token that changes on every API call while the path
/// (with its content hash) doesn't, so the image is cached by [Uri.path]:
/// a new token never re-downloads the file. Shows a quiet hand placeholder
/// when [url] is null, while loading and when loading fails. [mirror] flips
/// it horizontally for left-handed learners. Takes plain values — core
/// widgets don't import feature entities.
class SignAnimation extends StatelessWidget {
  const SignAnimation({
    super.key,
    required this.url,
    required this.label,
    this.size,
    this.mirror = false,
    this.borderRadius,
    this.cacheManager,
    this.asset,
  });

  /// Signed media URL, or null when the sign has none yet.
  final String? url;

  /// The same media bundled in the app (offline starter pack), shown when
  /// there is no [url] (offline, backend not running) or it fails to load.
  final String? asset;

  /// Read by screen readers, e.g. "Animation of the sign for ka".
  final String label;

  /// Square side (e.g. a list thumbnail). Null fills the parent.
  final double? size;

  /// Flip horizontally (left-handed learner).
  final bool mirror;

  /// Defaults to md for thumbnails, xl for a full-size frame (Figma).
  final BorderRadius? borderRadius;

  /// Injected in tests; the app uses the default disk cache.
  final BaseCacheManager? cacheManager;

  /// The cache key for a signed [url]: its path, without the token.
  static String cacheKeyFor(String url) => Uri.parse(url).path;

  bool get _thumbnail => size != null;

  @override
  Widget build(BuildContext context) {
    final radius =
        borderRadius ?? (_thumbnail ? IsharaRadius.brMd : IsharaRadius.brXl);
    final placeholder = _Placeholder(thumbnail: _thumbnail);
    final bundled = asset == null
        ? placeholder
        : Image.asset(
            asset!,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => placeholder,
          );
    final image = url == null
        ? bundled
        : CachedNetworkImage(
            imageUrl: url!,
            cacheKey: cacheKeyFor(url!),
            cacheManager: cacheManager,
            fit: BoxFit.contain,
            fadeInDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : IsharaMotion.fast,
            placeholder: (_, _) => bundled,
            errorWidget: (_, _, _) => bundled,
          );

    final framed = ClipRRect(
      borderRadius: radius,
      child: Transform.flip(flipX: mirror, child: image),
    );

    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: size == null
          ? framed
          : SizedBox.square(dimension: size, child: framed),
    );
  }
}

/// The frame's empty state: Figma's muted media frame (full size) or the
/// lavender `SignListTile` thumbnail, with a hand icon.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.thumbnail});

  final bool thumbnail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: thumbnail ? c.funLavenderSubtle : c.bgSurfaceMuted,
      child: Center(
        child: Icon(
          IsharaIcons.hand,
          size: thumbnail ? IsharaSizes.signThumbIcon : IsharaSizes.iconBoxMd,
          color: thumbnail ? c.textSecondary : c.textTertiary,
        ),
      ),
    );
  }
}
