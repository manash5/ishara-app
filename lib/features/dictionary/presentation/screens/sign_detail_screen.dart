import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/offline/offline_media.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/dictionary_models.dart';
import '../providers/dictionary_providers.dart';
import 'dictionary_screen.dart' show lockedSignMessage;
import '../../../profile/presentation/providers/profile_provider.dart';
import '../providers/signer_video_provider.dart';
import '../widgets/sign_detail_sections.dart';
import '../../../../core/connectivity/is_online.dart';

/// Figma "14 Sign detail" (Light 12:1025 · Dark 60:6840): pushed inside the
/// Dictionary branch, so the floating bottom bar stays visible and the
/// "Practise this sign" footer sits just above it.
class SignDetailScreen extends ConsumerWidget {
  const SignDetailScreen({super.key, required this.slug});

  final String slug;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      const DictionaryRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(signDetailProvider(slug));
    // Loaded alongside the sign, not after it.
    final learned = ref.watch(learnedSignSlugsProvider);
    final title = detail.value?.title ?? '';
    return Scaffold(
      backgroundColor: context.colors.bgCanvas,
      appBar: IsharaTopAppBar(title: title, onLeading: () => _back(context)),
      body: switch (detail) {
        AsyncValue(hasValue: true, :final value) =>
          value == null
              ? _Message(
                  child: StateMessage(
                    title: 'Sign not found',
                    body: 'This sign isn’t in the dictionary.',
                    actionLabel: 'Back to dictionary',
                    onAction: () => const DictionaryRoute().go(context),
                  ),
                )
              : _unlocked(context, ref, value, learned),
        AsyncValue(hasError: true) => _Message(
          child: StateMessage(
            title: 'Couldn’t load this sign',
            body: 'Check your connection and try again.',
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(signDetailProvider(slug)),
          ),
        ),
        _ => const _SignDetailSkeleton(),
      },
    );
  }

  /// The sign, once a finished lesson has taught it; otherwise how to
  /// unlock it (a deep link or an old route can still land here).
  Widget _unlocked(
    BuildContext context,
    WidgetRef ref,
    Sign sign,
    AsyncValue<Set<String>> learned,
  ) => switch (learned) {
    AsyncValue(value: final learned?) when learned.contains(sign.slug) =>
      _SignDetailBody(sign: sign),
    AsyncValue(hasValue: true) => _Message(
      child: StateMessage(
        title: 'Sign locked',
        body: lockedSignMessage,
        actionLabel: 'Go to lessons',
        onAction: () => const LearnRoute().go(context),
      ),
    ),
    AsyncValue(hasError: true) => _Message(
      child: StateMessage(
        title: 'Couldn’t check your progress',
        body: 'Check your connection and try again.',
        actionLabel: 'Try again',
        onAction: () => ref.invalidate(learnedSignSlugsProvider),
      ),
    ),
    _ => const _SignDetailSkeleton(),
  };
}

class _SignDetailBody extends ConsumerStatefulWidget {
  const _SignDetailBody({required this.sign});

  final Sign sign;

  @override
  ConsumerState<_SignDetailBody> createState() => _SignDetailBodyState();
}

class _SignDetailBodyState extends ConsumerState<_SignDetailBody> {
  /// Showing the NSL23 signer's video instead of the hand animation.
  bool _realSigner = false;
  bool _slowMotion = false;
  int _replays = 0;

  @override
  Widget build(BuildContext context) {
    final sign = widget.sign;
    final mirror = ref.watch(mirrorSignsProvider);
    final offline = ref.watch(isOnlineProvider).value == false;
    final videoUrl = sign.videoUrl;
    final letter = sign.kind == SignKind.letter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              IsharaSpacing.screenMargin,
              IsharaSpacing.s2,
              IsharaSpacing.screenMargin,
              IsharaSpacing.s4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_realSigner && videoUrl != null)
                  // Videos need a connection; the text below works offline.
                  SignVideo(
                    semanticLabel: 'Video of a signer: ${sign.meaningEn}',
                    offline: offline,
                    initiallyMirrored: mirror,
                    onSlowMotionChanged: (on) =>
                        setState(() => _slowMotion = on),
                    onReplay: () => setState(() => _replays++),
                    video: ref.watch(signerVideoBuilderProvider)(
                      videoUrl,
                      slowMotion: _slowMotion,
                      replays: _replays,
                    ),
                  )
                else
                  AspectRatio(
                    aspectRatio: SignVideoPlayer.largeAspectRatio,
                    child: SignAnimation(
                      url: sign.animationUrl,
                      asset: ref
                          .watch(offlineMediaProvider)
                          .animationAsset(sign.slug),
                      label: 'Animation of the sign for ${sign.meaningEn}',
                      mirror: mirror,
                    ),
                  ),
                if (videoUrl != null) ...[
                  const SizedBox(height: IsharaSpacing.s3),
                  IsharaButton(
                    label: _realSigner ? 'Show animation' : 'Watch real signer',
                    icon: _realSigner ? IsharaIcons.hand : IsharaIcons.video,
                    variant: IsharaButtonVariant.outlined,
                    onPressed: () => setState(() => _realSigner = !_realSigner),
                  ),
                ],
                const SizedBox(height: IsharaSpacing.s6),
                SignMeaningSection(
                  glyph: letter ? sign.glyph : null,
                  name: letter ? sign.meaningEn : sign.title,
                  categoryLabel: sign.category.label,
                  meaning: sign.meaningNe,
                  unverified: sign.verification == SignVerification.placeholder,
                ),
                const SizedBox(height: IsharaSpacing.s6),
                SignHowToSection(steps: sign.howToSteps),
                if (sign.attribution case final credit?) ...[
                  const SizedBox(height: IsharaSpacing.s6),
                  SignAttribution(text: credit),
                ],
              ],
            ),
          ),
        ),
        // Figma `footer` (12:1192), lifted above the floating bottom bar.
        Padding(
          padding: const EdgeInsets.fromLTRB(
            IsharaSpacing.screenMargin,
            IsharaSpacing.s3,
            IsharaSpacing.screenMargin,
            IsharaSizes.bottomBarContentPadding,
          ),
          child: IsharaButton(
            label: 'Practise this sign',
            icon: IsharaIcons.camera,
            onPressed: () => const PracticeRoute().push<void>(context),
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        IsharaSpacing.screenMargin,
        IsharaSpacing.s2,
        IsharaSpacing.screenMargin,
        IsharaSizes.bottomBarContentPadding,
      ),
      child: child,
    );
  }
}

/// Loading: the video frame and text lines as muted blocks.
class _SignDetailSkeleton extends StatelessWidget {
  const _SignDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final muted = BoxDecoration(
      color: context.colors.bgSurfaceMuted,
      borderRadius: IsharaRadius.brLg,
    );
    return Semantics(
      label: 'Loading sign',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            IsharaSpacing.screenMargin,
            IsharaSpacing.s2,
            IsharaSpacing.screenMargin,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AspectRatio(
                aspectRatio: SignVideoPlayer.largeAspectRatio,
                child: SignAnimation(url: null, label: 'Sign animation'),
              ),
              const SizedBox(height: IsharaSpacing.s6),
              Container(height: IsharaSpacing.s8, decoration: muted),
              const SizedBox(height: IsharaSpacing.s2),
              Container(height: IsharaSpacing.s10, decoration: muted),
            ],
          ),
        ),
      ),
    );
  }
}
