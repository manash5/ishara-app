import 'package:material_ui/material_ui.dart';

import 'sign_video_player.dart';

/// A large [SignVideoPlayer] that keeps its own slow-motion and mirror
/// state, so screens don't each re-implement the toggles (Dictionary sign
/// detail 14, lesson exercises 18–19).
///
/// The real video is injected as [video]; it hears about the toggles through
/// [onSlowMotionChanged] and [onReplay] (mirroring is done here).
class SignVideo extends StatefulWidget {
  const SignVideo({
    super.key,
    required this.semanticLabel,
    this.video,
    this.offline = false,
    this.initiallyMirrored = false,
    this.onSlowMotionChanged,
    this.onReplay,
  });

  /// Shown instead of the video offline (videos need a connection).
  static const offlineMessage = 'Connect to the internet to watch this sign.';

  /// e.g. "Sign video: Namaste". In recognise exercises use a label that
  /// doesn't name the sign, so it doesn't give the answer away.
  final String semanticLabel;
  final Widget? video;

  /// No connection: show [offlineMessage] instead of the video.
  final bool offline;

  /// Start mirrored, e.g. for a left-handed learner.
  final bool initiallyMirrored;

  /// The slow-motion toggle changed (the injected video sets its speed).
  final ValueChanged<bool>? onSlowMotionChanged;

  /// Replay tapped (the injected video restarts).
  final VoidCallback? onReplay;

  @override
  State<SignVideo> createState() => _SignVideoState();
}

class _SignVideoState extends State<SignVideo> {
  bool _slowMotion = false;
  late bool _mirrored = widget.initiallyMirrored;

  @override
  Widget build(BuildContext context) {
    return SignVideoPlayer(
      semanticLabel: widget.semanticLabel,
      video: widget.video,
      unavailableMessage: widget.offline ? SignVideo.offlineMessage : null,
      slowMotion: _slowMotion,
      mirrored: _mirrored,
      // The placeholder has nothing to restart.
      onReplay: widget.onReplay ?? () {},
      onToggleSlowMotion: () {
        setState(() => _slowMotion = !_slowMotion);
        widget.onSlowMotionChanged?.call(_slowMotion);
      },
      onToggleMirror: () => setState(() => _mirrored = !_mirrored),
    );
  }
}
