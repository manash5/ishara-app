import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mediapipe_hand_landmark_source.dart';
import '../../domain/hand_landmark_source.dart';

/// The live front-camera image behind a camera screen, sized so the hand
/// overlay lines up with it.
///
/// [builder] gets the preview (null for the scripted fake camera, which then
/// shows the Figma placeholder) and the portrait aspect ratio of the camera
/// image (null = fill the space). Wrap the whole `CameraFeed` (preview +
/// overlay) in that ratio: then the 0–1 landmarks match the picture.
class CameraPreviewView extends StatelessWidget {
  const CameraPreviewView({
    super.key,
    required this.source,
    required this.builder,
  });

  final HandLandmarkSource source;
  final Widget Function(BuildContext context, Widget? preview, double? aspect)
  builder;

  @override
  Widget build(BuildContext context) {
    final source = this.source;
    if (source is! MediaPipeHandLandmarkSource) {
      return builder(context, null, null);
    }
    return ValueListenableBuilder<CameraController?>(
      valueListenable: source.controller,
      builder: (context, controller, _) {
        if (controller == null || !controller.value.isInitialized) {
          return builder(context, null, null);
        }
        // The plugin reports a landscape ratio; the app is portrait.
        final aspect = 1 / controller.value.aspectRatio;
        return builder(context, CameraPreview(controller), aspect);
      },
    );
  }
}
