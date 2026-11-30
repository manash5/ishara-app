import 'package:material_ui/material_ui.dart';

import '../../../../core/offline/offline_media.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../dictionary/domain/entities/sign.dart';

/// The signs of the lesson being played (from `GET /lessons/:id`), by slug,
/// and whether to mirror them (left-handed learner). The exercise views
/// read it to show each sign's hand animation.
class LessonSigns extends InheritedWidget {
  LessonSigns({
    super.key,
    required List<Sign> signs,
    required this.mirror,
    this.media = OfflineMedia.none,
    required super.child,
  }) : bySlug = {for (final s in signs) s.slug: s};

  final Map<String, Sign> bySlug;
  final bool mirror;

  /// Bundled media (offline starter pack) used when a sign has no URL.
  final OfflineMedia media;

  /// The nearest scope, or an empty one (e.g. a view tested on its own).
  static LessonSigns of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LessonSigns>() ??
      LessonSigns(signs: const [], mirror: false, child: const SizedBox());

  Sign? operator [](String? slug) => slug == null ? null : bySlug[slug];

  @override
  bool updateShouldNotify(LessonSigns oldWidget) =>
      oldWidget.bySlug != bySlug ||
      oldWidget.mirror != mirror ||
      oldWidget.media != media;
}

/// The looping hand animation of [slug] for a large player frame. Null when
/// the lesson has no media for it (the frame then shows its placeholder).
/// Mirroring is left to the player's own mirror toggle.
Widget? lessonAnimation(
  BuildContext context,
  String? slug, {
  required String label,
}) {
  final scope = LessonSigns.of(context);
  final sign = scope[slug];
  if (sign == null) return null;
  return SignAnimation(
    url: sign.animationUrl,
    asset: scope.media.animationAsset(slug),
    label: label,
  );
}

/// The hand animation of [slug] for a small video option (pick the sign,
/// match pairs), mirrored for a left-handed learner. Labels never name the
/// sign: that would give the answer away.
Widget? optionAnimation(
  BuildContext context,
  String? slug, {
  required String label,
}) {
  final scope = LessonSigns.of(context);
  final sign = scope[slug];
  if (sign == null) return null;
  return SignAnimation(
    url: sign.animationUrl,
    asset: scope.media.animationAsset(slug),
    label: label,
    mirror: scope.mirror,
    borderRadius: IsharaRadius.brMd,
  );
}
