import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../widgets/network_signer_video.dart';

part 'signer_video_provider.g.dart';

/// Builds the real-signer video for a signed [url] (muted, looping).
/// [slowMotion] plays it at half speed; a change of [replays] restarts it.
typedef SignerVideoBuilder = Widget Function(
  String url, {
  required bool slowMotion,
  required int replays,
});

/// The video plugin sits behind this so widget tests swap in a fake.
@Riverpod(keepAlive: true)
SignerVideoBuilder signerVideoBuilder(Ref ref) =>
    (url, {required slowMotion, required replays}) =>
        NetworkSignerVideo(url: url, slowMotion: slowMotion, replays: replays);
