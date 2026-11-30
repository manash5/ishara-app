import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/theme.dart';

/// The NSL23 signer's MP4 from a signed URL: muted (Deaf-first; nothing
/// relies on sound), looping and autoplaying. Shown inside `SignVideo`,
/// which adds the frame, mirror and slow-motion controls.
class NetworkSignerVideo extends StatefulWidget {
  const NetworkSignerVideo({
    super.key,
    required this.url,
    this.slowMotion = false,
    this.replays = 0,
  });

  final String url;
  final bool slowMotion;

  /// Bumped by the replay button; any change restarts the video.
  final int replays;

  static const double _slowSpeed = 0.5;

  @override
  State<NetworkSignerVideo> createState() => _NetworkSignerVideoState();
}

class _NetworkSignerVideoState extends State<NetworkSignerVideo> {
  late VideoPlayerController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  void _open() {
    _failed = false;
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller
        .initialize()
        .then((_) async {
          await _controller.setVolume(0);
          await _controller.setLooping(true);
          await _controller.setPlaybackSpeed(
            widget.slowMotion ? NetworkSignerVideo._slowSpeed : 1,
          );
          await _controller.play();
          if (mounted) setState(() {});
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void didUpdateWidget(NetworkSignerVideo old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) {
      _controller.dispose();
      _open();
      return;
    }
    if (!_controller.value.isInitialized) return;
    if (old.slowMotion != widget.slowMotion) {
      _controller.setPlaybackSpeed(
        widget.slowMotion ? NetworkSignerVideo._slowSpeed : 1,
      );
    }
    if (old.replays != widget.replays) {
      _controller
        ..seekTo(Duration.zero)
        ..play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (_failed) {
      return ColoredBox(
        color: c.bgSurfaceMuted,
        child: Center(
          child: Icon(
            IsharaIcons.video,
            size: IsharaSizes.iconBoxMd,
            color: c.textTertiary,
          ),
        ),
      );
    }
    if (!_controller.value.isInitialized) {
      return ColoredBox(
        color: c.bgSurfaceMuted,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return ColoredBox(
      color: c.bgSurfaceMuted,
      child: Center(
        child: AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}
