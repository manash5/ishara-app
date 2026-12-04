import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../recognition/data/recognition_providers.dart';
import '../../../recognition/presentation/providers/balloon_pop_session.dart';
import '../../../recognition/presentation/providers/camera_session_state.dart';
import '../../domain/balloon_pop_game.dart';
import '../providers/lesson_models.dart';
import 'camera_exercise_layout.dart';

/// The camera checkpoint (docs/game-rules.md → Camera checkpoint): balloons
/// with letters rise over the live camera; signing a visible letter pops it.
/// A 3-2-1 countdown starts once the camera is ready; the round ends after
/// the time or [BalloonPopExercise.maxEscapes] escapes, then reports
/// correct (enough pops) or almost (Try again starts a new round). Camera
/// mistakes never cost hearts.
class BalloonPopExerciseView extends ConsumerStatefulWidget {
  const BalloonPopExerciseView({
    super.key,
    required this.exercise,
    required this.state,
    required this.onSkip,
    required this.onResult,
    this.random,
  });

  final BalloonPopExercise exercise;
  final LessonPlayerState state;
  final VoidCallback onSkip;
  final ValueChanged<CameraOutcome> onResult;

  /// Seeds balloon letters and lanes (tests).
  final math.Random? random;

  @override
  ConsumerState<BalloonPopExerciseView> createState() =>
      _BalloonPopExerciseViewState();
}

class _BalloonPopExerciseViewState extends ConsumerState<BalloonPopExerciseView>
    with SingleTickerProviderStateMixin {
  late BalloonPopGame _game;
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Set<String> _visible = const {};
  bool _reported = false;

  BalloonPopSessionProvider get _provider => balloonPopSessionProvider(
    BalloonPopSession.keyFor(widget.exercise.letters.map((l) => l.slug)),
  );

  @override
  void initState() {
    super.initState();
    _game = _newGame();
    _ticker = createTicker(_onTick)..start();
  }

  BalloonPopGame _newGame() => BalloonPopGame(
    letters: widget.exercise.letters,
    duration: widget.exercise.duration,
    maxEscapes: widget.exercise.maxEscapes,
    passPops: widget.exercise.passPops,
    random: widget.random,
  );

  @override
  void didUpdateWidget(BalloonPopExerciseView old) {
    super.didUpdateWidget(old);
    // "Try again" after a round: a fresh round.
    if (old.state.phase == LessonPhase.feedback &&
        widget.state.phase == LessonPhase.answering &&
        _game.phase == BalloonPopPhase.over) {
      _game = _newGame();
      _reported = false;
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = elapsed - _last;
    _last = elapsed;
    // Time stands still until the camera is up (and while a sheet is open).
    if (ref.read(_provider).camera != CameraStatus.ready ||
        widget.state.phase != LessonPhase.answering) {
      return;
    }
    setState(() => _game.tick(dt));
    final visible = _game.visibleSlugs;
    if (visible.length != _visible.length || !visible.containsAll(_visible)) {
      _visible = visible;
      ref.read(_provider.notifier).setVisible(visible);
    }
    if (_game.phase == BalloonPopPhase.over && !_reported) {
      _reported = true;
      _ticker.stop(); // the round is over: no more frames until Try again
      widget.onResult(
        _game.passed ? CameraOutcome.correct : CameraOutcome.almost,
      );
    }
  }

  void _onSigned(String slug) {
    if (_game.pop(slug) != null) {
      IsharaFeedback.correct();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(_provider);
    ref.listen(_provider.select((s) => s.signedCount), (previous, next) {
      final signed = ref.read(_provider).signed;
      if (next > (previous ?? 0) && signed != null) _onSigned(signed);
    });
    final e = widget.exercise;
    final candidate = e.letters
        .where((l) => l.slug == session.candidate)
        .firstOrNull;
    return CameraExerciseLayout(
      eyebrow: e.eyebrow,
      title: 'Pop the balloons',
      landmarks: session.landmarks,
      stats: session.stats,
      source: ref.watch(
        handLandmarkSourceProvider(
          BalloonPopTarget([for (final l in e.letters) l.slug]),
        ),
      ),
      camera: session.camera,
      onRetryCamera: ref.read(_provider.notifier).retryCamera,
      hint:
          'Sign the letter on a balloon to pop it. Pop ${e.passPops} to pass.',
      below: _Hud(game: _game),
      layer: _BalloonLayer(
        game: _game,
        candidate: session.candidate,
        holdProgress: session.holdProgress,
      ),
      status: session.hand == HandStatus.noHand
          ? const IsharaChip(
              label: 'Show your hand in the frame',
              tone: IsharaChipTone.neutral,
              icon: IsharaIcons.hand,
            )
          : IsharaChip(
              label: candidate == null
                  ? 'Sign a balloon letter'
                  : 'Hold ${candidate.glyph} still',
              tone: IsharaChipTone.success,
              icon: IsharaIcons.target,
            ),
      onSkip: widget.onSkip,
    );
  }
}

/// Time, score, combo and the escapes left, under the prompt.
class _Hud extends StatelessWidget {
  const _Hud({required this.game});

  final BalloonPopGame game;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final seconds = game.timeLeft.inMilliseconds / 1000;
    final time = '0:${seconds.ceil().toString().padLeft(2, '0')}';
    final left = game.maxEscapes - game.escapes;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        IsharaSpacing.screenMargin,
        0,
        IsharaSpacing.screenMargin,
        IsharaSpacing.s3,
      ),
      child: Wrap(
        spacing: IsharaSpacing.s2,
        runSpacing: IsharaSpacing.s2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          IsharaChip(
            key: const Key('balloon-time'),
            label: time,
            tone: IsharaChipTone.neutral,
            icon: IsharaIcons.clock,
          ),
          IsharaChip(
            key: const Key('balloon-score'),
            label: '${game.pops}/${game.passPops} popped · ${game.score}',
            tone: game.passed ? IsharaChipTone.success : IsharaChipTone.neutral,
            icon: IsharaIcons.target,
          ),
          if (game.combo > 1)
            IsharaChip(
              key: const Key('balloon-combo'),
              label: '×${game.multiplier} combo',
              tone: IsharaChipTone.success,
              icon: IsharaIcons.zap,
            ),
          Semantics(
            label: '$left of ${game.maxEscapes} balloons can still escape',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < game.maxEscapes; i++)
                  Icon(
                    i < left ? IsharaIcons.heart : IsharaIcons.heartCrack,
                    size: 20,
                    color: i < left ? c.dangerDefault : c.textTertiary,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The balloons over the camera, plus the countdown and the round's end.
class _BalloonLayer extends StatelessWidget {
  const _BalloonLayer({
    required this.game,
    required this.candidate,
    required this.holdProgress,
  });

  static const size = 68.0;

  final BalloonPopGame game;
  final String? candidate;
  final double holdProgress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    final fills = [c.funPeach, c.funLavender, c.funMint, c.funGold, c.funLime];
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (final b in game.balloons)
            Positioned(
              key: ValueKey('balloon-${b.id}'),
              left: b.x * box.maxWidth - size / 2,
              top: b.y * box.maxHeight - size / 2,
              child: _BalloonView(
                balloon: b,
                fill: fills[b.id % fills.length],
                holding: !b.popped && b.letter.slug == candidate
                    ? holdProgress
                    : null,
              ),
            ),
          if (game.phase == BalloonPopPhase.countdown)
            Center(
              child: Text(
                '${game.countdownSeconds}',
                key: const Key('balloon-countdown'),
                style: s.displaySmall.copyWith(color: c.staticWhite),
              ),
            ),
          if (game.phase == BalloonPopPhase.over)
            Center(
              child: Text(
                game.passed ? 'Checkpoint passed!' : 'Round over',
                style: s.titleLarge.copyWith(color: c.staticWhite),
              ),
            ),
        ],
      ),
    );
  }
}

class _BalloonView extends StatelessWidget {
  const _BalloonView({
    required this.balloon,
    required this.fill,
    required this.holding,
  });

  final Balloon balloon;
  final Color fill;

  /// Hold progress (0–1) when the learner is signing this letter.
  final double? holding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = context.textStyles;
    const size = _BalloonLayer.size;
    final burst = balloon.popped
        ? (balloon.poppedFor! / BalloonPopGame.popAnimation).clamp(0.0, 1.0)
        : 0.0;
    return Semantics(
      label: balloon.popped
          ? 'Popped ${balloon.letter.glyph}'
          : 'Balloon ${balloon.letter.glyph}',
      child: Opacity(
        opacity: 1 - burst,
        child: Transform.scale(
          scale: 1 + burst * 0.6,
          child: SizedBox(
            width: size,
            height: size + 16,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // The string.
                Positioned(
                  top: size - 4,
                  child: Container(width: 2, height: 20, color: c.staticWhite),
                ),
                Container(
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fill,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.staticWhite, width: 2),
                  ),
                  child: Text(
                    balloon.letter.glyph,
                    style: s.titleLarge.copyWith(color: c.textOnAccent),
                  ),
                ),
                if (holding != null)
                  SizedBox(
                    width: size,
                    height: size,
                    child: CircularProgressIndicator(
                      value: holding,
                      strokeWidth: 5,
                      color: c.successDefault,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
