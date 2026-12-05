import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/offline/offline_media.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/dictionary_models.dart';
import '../providers/dictionary_providers.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/dictionary_hero_header.dart';
import '../widgets/dictionary_search_field.dart';

/// Shown when a learner taps a sign no finished lesson has taught yet.
const lockedSignMessage =
    'Finish the lesson that teaches this sign to unlock it.';

/// Figma "13 Dictionary" (Light 12:820 · Dark 60:6816): a tab root in the
/// bottom-bar shell. Hero header with search, then a content panel with the
/// "All signs" section, category filters and the sign list.
class DictionaryScreen extends ConsumerWidget {
  const DictionaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final count = ref.watch(signsProvider()).value?.length;
    final learned = ref.watch(learnedSignSlugsProvider).value?.length;
    final category = ref.watch(dictionaryCategoryProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // White status-bar icons over the teal hero.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: c.bgSurface,
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(
            bottom:
                IsharaSizes.bottomBarContentPadding -
                IsharaSpacing.screenMargin,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DictionaryHeroHeader(
                title: 'Dictionary',
                subtitle: switch ((learned, count)) {
                  (final l?, final n?) => '$l of $n signs learned',
                  (null, final n?) => '$n signs · Nepali Sign Language',
                  _ => 'Nepali Sign Language',
                },
                bottom: const DictionarySearchField(),
              ),
              ContentPanel(
                children: [
                  SectionHeader(
                    title: 'All signs',
                    actionLabel: 'A–Z',
                    onAction: () => ref
                        .read(dictionarySortAlphabeticalProvider.notifier)
                        .toggle(),
                  ),
                  CategoryFilterBar(
                    selected: category,
                    onSelected: (value) => ref
                        .read(dictionaryCategoryProvider.notifier)
                        .select(value),
                  ),
                  const _SignList(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignList extends ConsumerWidget {
  const _SignList();

  void _clearFilters(WidgetRef ref) {
    ref.read(dictionaryQueryProvider.notifier).setQuery('');
    ref.read(dictionaryCategoryProvider.notifier).select(null);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(groupedDictionarySignsProvider);
    return switch (groups) {
      AsyncValue(:final value?, hasValue: true) => _data(context, ref, value),
      AsyncValue(hasError: true) => StateMessage(
        title: 'Couldn’t load signs',
        body: 'Check your connection and try again.',
        actionLabel: 'Try again',
        onAction: () => ref.invalidate(signsProvider()),
      ),
      _ => const ListSkeleton(
        itemHeight: IsharaSizes.listTileHeight,
        semanticLabel: 'Loading signs',
      ),
    };
  }

  Widget _data(BuildContext context, WidgetRef ref, List<SignGroup> groups) {
    if (groups.isEmpty) {
      final filtered =
          ref.watch(dictionaryQueryProvider).trim().isNotEmpty ||
          ref.watch(dictionaryCategoryProvider) != null;
      if (!filtered) {
        return const StateMessage(
          title: 'No signs yet',
          body: 'Signs you can learn will appear here.',
        );
      }
      final query = ref.watch(dictionaryQueryProvider).trim();
      return StateMessage(
        title: 'No signs found',
        body: query.isEmpty
            ? 'There are no signs in this category yet.'
            : 'No signs match “$query”.',
        actionLabel: 'Clear search',
        onAction: () => _clearFilters(ref),
      );
    }
    final mirror = ref.watch(mirrorSignsProvider);
    final media = ref.watch(offlineMediaProvider);
    // Until the learned list loads (or if it can't), every sign stays locked.
    final learned = ref.watch(learnedSignSlugsProvider).value ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var g = 0; g < groups.length; g++) ...[
          if (groups[g].title.isNotEmpty) ...[
            if (g > 0) const SizedBox(height: IsharaSpacing.s4),
            SectionHeader(title: groups[g].title),
            const SizedBox(height: IsharaSpacing.s2),
          ],
          for (var i = 0; i < groups[g].signs.length; i++) ...[
            if (i > 0) const SizedBox(height: IsharaSpacing.s2),
            _SignTile(
              sign: groups[g].signs[i],
              mirror: mirror,
              posterAsset: media.posterAsset(groups[g].signs[i].slug),
              locked: !learned.contains(groups[g].signs[i].slug),
            ),
          ],
        ],
      ],
    );
  }
}

/// One row: poster thumbnail, the glyph (letters) or word, and its meaning.
class _SignTile extends StatelessWidget {
  const _SignTile({
    required this.sign,
    required this.mirror,
    required this.locked,
    this.posterAsset,
  });

  final Sign sign;
  final bool mirror;

  /// No finished lesson has taught this sign yet.
  final bool locked;

  /// The bundled poster (offline starter pack), if this sign has one.
  final String? posterAsset;

  @override
  Widget build(BuildContext context) {
    final letter = sign.kind == SignKind.letter && sign.glyph != null;
    return SignListTile(
      title: letter ? sign.glyph! : sign.meaningEn,
      subtitle: letter ? sign.meaningEn : sign.category.label,
      thumbnail: SignAnimation(
        url: sign.posterUrl,
        asset: posterAsset,
        label: 'Poster of the sign for ${sign.meaningEn}',
        size: IsharaSizes.signThumb,
        mirror: mirror,
      ),
      locked: locked,
      onTap: locked
          ? () => IsharaSnackbar.show(
              context,
              message: lockedSignMessage,
              icon: IsharaIcons.lock,
            )
          : () => SignDetailRoute(slug: sign.slug).go(context),
    );
  }
}
