import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/offline/offline_media.dart';
import '../../../../core/perf/perf_trace.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../dictionary/domain/entities/sign.dart';
import '../../../lesson/presentation/widgets/exercise_prompt.dart';
import '../../../lesson/presentation/widgets/fingerspell_letter_tile.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../recognition/data/recognition_providers.dart';
import '../../../recognition/domain/letter_matcher.dart';
import '../../../recognition/presentation/providers/camera_session_state.dart';
import '../../../recognition/presentation/providers/recognition_controller.dart';
import '../../../recognition/presentation/widgets/camera_preview_view.dart';
import '../providers/practice_letters_provider.dart';

/// Free fingerspelling practice (the bottom bar's centre camera action), laid
/// out like Figma 23–25 in the camera (dark) theme: pick a letter, see its
/// animation, sign it into the front camera and watch the match score.
///
/// Everything runs on the phone ("Works offline"): nothing from the camera is
/// stored or sent. Feedback is visual (+ a light haptic on a match). The
/// number is a "match score" — practice feedback, never "accuracy".
class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  static const title = 'Practice';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Camera screens always use the dark theme (ui.md).
    return Theme(
      data: AppTheme.dark,
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: _PracticeBody(),
      ),
    );
  }
}

class _PracticeBody extends ConsumerStatefulWidget {
  const _PracticeBody();

  @override
  ConsumerState<_PracticeBody> createState() => _PracticeBodyState();
}

class _PracticeBodyState extends ConsumerState<_PracticeBody> {
  /// Letters matched in this visit (shown as done tiles).
  final _done = <String>{};

  void _pick(String slug) =>
      ref.read(recognitionControllerProvider.notifier).setTarget(slug);

  void _next(List<Sign> letters, String current) {
    final i = letters.indexWhere((s) => s.slug == current);
    _pick(letters[(i + 1) % letters.length].slug);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final letters = ref.watch(practiceLettersProvider);
    final session = ref.watch(recognitionControllerProvider);
    ref.listen(recognitionControllerProvider, (previous, next) {
      if (next.recognition is MatchedState &&
          previous?.recognition is! MatchedState) {
        setState(() => _done.add(next.target!));
        HapticFeedback.mediumImpact();
      }
    });

    final list = letters.value;
    // The first letter is the default target once the list is known.
    if (list != null && list.isNotEmpty && session.target == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(recognitionControllerProvider).target == null) {
          _pick(list.first.slug);
        }
      });
    }

    return Scaffold(
      backgroundColor: c.bgCamera,
      appBar: IsharaTopAppBar(
        title: PracticeScreen.title,
        leading: IsharaAppBarLeading.close,
        onLeading: () => Navigator.of(context).maybePop(),
      ),
      body: SafeArea(
        top: false,
        child: switch (letters) {
          AsyncValue(value: final list?) when list.isEmpty => const Padding(
            padding: EdgeInsets.all(IsharaSpacing.screenMargin),
            child: StateMessage(
              title: 'No letters to practise yet',
              body:
                  'Letters the app can check with the camera will appear '
                  'here.',
            ),
          ),
          AsyncValue(value: final list?) => _PracticeContent(
            letters: list,
            session: session,
            done: _done,
            onPick: _pick,
            onNext: () => _next(list, session.target!),
            onTryAgain: () =>
                ref.read(recognitionControllerProvider.notifier).reset(),
          ),
          AsyncValue(:final error) => LoadStateView(
            error: error,
            errorTitle: 'Couldn’t load the letters',
            onRetry: () => ref.invalidate(practiceLettersProvider),
            loadingLabel: 'Loading letters',
          ),
        },
      ),
    );
  }
}

class _PracticeContent extends ConsumerWidget {
  const _PracticeContent({
    required this.letters,
    required this.session,
    required this.done,
    required this.onPick,
    required this.onNext,
    required this.onTryAgain,
  });

  final List<Sign> letters;
  final LetterRecognitionState session;
  final Set<String> done;
  final ValueChanged<String> onPick;
  final VoidCallback onNext;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = letters.firstWhere(
      (s) => s.slug == session.target,
      orElse: () => letters.first,
    );
    final leftHanded =
        ref.watch(userProfileProvider).value?.dominantHand == Hand.left;
    final matched = session.recognition is MatchedState;
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                IsharaSpacing.screenMargin,
                IsharaSpacing.s2,
                IsharaSpacing.screenMargin,
                IsharaSpacing.s3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ExercisePrompt(
                      eyebrow: 'Practice',
                      title: '${target.glyph ?? ''}  ·  ${target.meaningEn}',
                    ),
                  ),
                  const SizedBox(width: IsharaSpacing.s3),
                  // Figma 23 reference: here the letter's hand animation.
                  SizedBox(
                    key: const Key('practice-target-animation'),
                    width: IsharaSizes.referencePipWidth,
                    height: IsharaSizes.referencePipWidth,
                    child: SignAnimation(
                      url: target.animationUrl,
                      asset: ref
                          .watch(offlineMediaProvider)
                          .animationAsset(target.slug),
                      label: 'Animation of the sign for ${target.meaningEn}',
                      mirror: leftHanded,
                      borderRadius: IsharaRadius.brSm,
                    ),
                  ),
                ],
              ),
            ),
            _LetterPicker(
              letters: letters,
              current: target.slug,
              done: done,
              onPick: onPick,
            ),
            Expanded(child: _CameraArea(session: session)),
            _MatchMeter(session: session),
          ],
        ),
        if (matched)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FeedbackSheet(
              key: const Key('practice-matched'),
              result: FeedbackResult.correct,
              title: 'Matched!',
              message:
                  'You signed ${target.glyph ?? target.meaningEn} '
                  '(${target.meaningEn}). Match score '
                  '${session.recognition.score.round()}.',
              actionLabel: 'Next letter',
              onContinue: onNext,
              secondaryLabel: 'Try again',
              onSecondary: onTryAgain,
            ),
          ),
      ],
    );
  }
}

/// Figma 25 letter row, scrollable: tap a tile to practise that letter.
class _LetterPicker extends StatelessWidget {
  const _LetterPicker({
    required this.letters,
    required this.current,
    required this.done,
    required this.onPick,
  });

  final List<Sign> letters;
  final String current;
  final Set<String> done;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: IsharaSizes.letterTileHeight + IsharaSpacing.s3,
      child: ListView.separated(
        key: const Key('practice-letter-picker'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          IsharaSpacing.screenMargin,
          0,
          IsharaSpacing.screenMargin,
          IsharaSpacing.s3,
        ),
        itemCount: letters.length,
        separatorBuilder: (_, _) => const SizedBox(width: IsharaSpacing.s2),
        itemBuilder: (context, i) {
          final sign = letters[i];
          final state = sign.slug == current
              ? LetterTileState.current
              : done.contains(sign.slug)
              ? LetterTileState.done
              : LetterTileState.todo;
          return Semantics(
            button: true,
            selected: state == LetterTileState.current,
            onTapHint: 'practise ${sign.meaningEn}',
            child: GestureDetector(
              key: Key('practice-letter-${sign.slug}'),
              onTap: () => onPick(sign.slug),
              child: FingerspellLetterTile(
                letter: sign.glyph ?? sign.meaningEn,
                state: state,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The live camera (or why it isn't there) with the state chip.
class _CameraArea extends ConsumerWidget {
  const _CameraArea({required this.session});

  final LetterRecognitionState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(recognitionControllerProvider.notifier);
    final Widget? blocked = switch (session.camera) {
      CameraStatus.permissionDenied => StateMessage(
        title: 'Camera needed',
        body:
            'Practice compares your hand with the letter using the front '
            'camera. Everything stays on your phone — nothing is recorded '
            'or sent.',
        actionLabel: 'Allow camera',
        onAction: controller.retryCamera,
      ),
      CameraStatus.permanentlyDenied => StateMessage(
        title: 'Camera is turned off for Ishara',
        body:
            'Turn on the camera for Ishara in your phone’s settings, then '
            'come back. Nothing from the camera is recorded or sent.',
        actionLabel: 'Open settings',
        onAction: () async {
          await openAppSettings();
          await controller.retryCamera();
        },
      ),
      CameraStatus.unavailable => StateMessage(
        title: 'Camera not available',
        body:
            'The front camera couldn’t be opened. Close other camera apps '
            'and try again.',
        actionLabel: 'Try again',
        onAction: controller.retryCamera,
      ),
      _ when session.model == ModelStatus.failed => const StateMessage(
        title: 'Letter checking isn’t available',
        body: 'The letter model couldn’t be loaded on this phone.',
      ),
      _ => null,
    };
    if (blocked != null) {
      return Padding(
        padding: const EdgeInsets.all(IsharaSpacing.screenMargin),
        child: Center(child: blocked),
      );
    }

    final source = ref.watch(
      handLandmarkSourceProvider(const PracticeTarget()),
    );
    return ClipRRect(
      borderRadius: IsharaRadius.brSheet,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreviewView(
            source: source,
            builder: (context, preview, aspect) {
              final feed = CameraFeed(
                preview: preview,
                landmarks: session.landmarks,
                // The preview is mirrored like a mirror; so is the overlay.
                mirror: true,
                overlay: session.landmarks == null
                    ? HandOverlayStyle.ghost
                    : HandOverlayStyle.live,
              );
              return aspect == null
                  ? feed
                  : Center(
                      child: AspectRatio(aspectRatio: aspect, child: feed),
                    );
            },
          ),
          Positioned(
            left: IsharaSpacing.s4,
            top: IsharaSpacing.s4,
            child: _StateChip(session: session),
          ),
          const Positioned(
            right: IsharaSpacing.s4,
            bottom: IsharaSpacing.s4,
            child: IsharaChip(
              label: 'Works offline',
              tone: IsharaChipTone.neutral,
              icon: IsharaIcons.wifiOff,
            ),
          ),
          if (kDebugMode || kPerfTrace)
            Positioned(
              right: IsharaSpacing.s4,
              top: IsharaSpacing.s4,
              child: IsharaChip(
                key: const Key('recognition-debug-stats'),
                label: kPerfTrace
                    ? _perfLabel()
                    : '${session.stats.fps.round()} fps · '
                          '${session.stats.latencyMs.toStringAsFixed(1)} ms',
                tone: IsharaChipTone.neutral,
              ),
            ),
          if ((kDebugMode || kPerfTrace) && session.debugLeaders.isNotEmpty)
            Positioned(
              right: IsharaSpacing.s4,
              top: IsharaSpacing.s4 + IsharaSpacing.s10,
              child: IsharaChip(
                key: const Key('recognition-debug-leaders'),
                label: [
                  for (final (label, p) in session.debugLeaders)
                    '$label ${(p * 100).round()}%',
                ].join(' · '),
                tone: IsharaChipTone.neutral,
              ),
            ),
        ],
      ),
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.session});

  final LetterRecognitionState session;

  @override
  Widget build(BuildContext context) {
    final (label, tone, icon) = switch (session.recognition) {
      _ when session.camera == CameraStatus.starting => (
        'Starting the camera',
        IsharaChipTone.neutral,
        IsharaIcons.camera,
      ),
      NoHandState() => (
        'Show your hand in the frame',
        IsharaChipTone.neutral,
        IsharaIcons.hand,
      ),
      TrackingState() when session.motion => (
        'Do the movement, then hold',
        IsharaChipTone.neutral,
        IsharaIcons.scan,
      ),
      TrackingState() => (
        'Hand detected',
        IsharaChipTone.neutral,
        IsharaIcons.scan,
      ),
      AlmostState() => (
        'Almost — hold still',
        IsharaChipTone.accent,
        IsharaIcons.target,
      ),
      MatchedState() => ('Matched!', IsharaChipTone.success, IsharaIcons.check),
    };
    return IsharaChip(
      key: const Key('practice-state'),
      label: label,
      tone: tone,
      icon: icon,
    );
  }
}

/// Match score: the smoothed probability of the target letter × 100.
class _MatchMeter extends StatelessWidget {
  const _MatchMeter({required this.session});

  final LetterRecognitionState session;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    final r = session.recognition;
    final score = r is NoHandState ? null : r.score.round();
    final colour = switch (r) {
      MatchedState() => c.successDefault,
      AlmostState() => c.accentDefault,
      _ => c.textTertiary,
    };
    return Padding(
      padding: const EdgeInsets.all(IsharaSpacing.screenMargin),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              label: score == null
                  ? 'Match score: no hand yet'
                  : 'Match score $score out of 100',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Match score',
                          overflow: TextOverflow.ellipsis,
                          style: s.labelMedium.copyWith(color: c.textSecondary),
                        ),
                      ),
                      Text(
                        score == null ? '—' : '$score',
                        key: const Key('practice-score'),
                        style: s.titleMedium.copyWith(color: c.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: IsharaSpacing.s2),
                  ClipRRect(
                    borderRadius: IsharaRadius.brFull,
                    child: LinearProgressIndicator(
                      key: const Key('practice-meter'),
                      value: (score ?? 0) / 100,
                      minHeight: IsharaSpacing.s2,
                      backgroundColor: c.bgSurface,
                      valueColor: AlwaysStoppedAnimation(colour),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Performance mode overlay: shown-frames per second and the median
/// camera-to-screen latency of the last 30 frames.
String _perfLabel() {
  final t = PerfTracer.instance;
  final ms = t.recentLatencyMs;
  return '${t.recentFps} fps · ${ms == null ? '–' : ms.toStringAsFixed(0)} ms';
}
