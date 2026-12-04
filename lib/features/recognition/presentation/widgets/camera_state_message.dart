import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/widgets/widgets.dart';
import '../providers/camera_session_state.dart';

/// Why a camera screen has no camera (Practice, the lesson camera exercises,
/// the onboarding setup check), with the way out: ask again, open the
/// system settings, or try again.
class CameraStateMessage extends StatelessWidget {
  const CameraStateMessage({
    super.key,
    required this.status,
    required this.onRetry,
    this.purpose =
        'Ishara compares your hand with the letter using the front camera.',
  });

  /// Whether [status] needs this message instead of the camera.
  static bool blocks(CameraStatus status) => switch (status) {
    CameraStatus.permissionDenied ||
    CameraStatus.permanentlyDenied ||
    CameraStatus.unavailable => true,
    CameraStatus.starting || CameraStatus.ready => false,
  };

  final CameraStatus status;

  /// Opens the camera again (after the learner allowed it, or came back
  /// from the settings).
  final Future<void> Function() onRetry;

  /// What the camera is for, first sentence of the permission message.
  final String purpose;

  static const _private =
      'Everything stays on your phone — nothing is '
      'recorded or sent.';

  @override
  Widget build(BuildContext context) => switch (status) {
    CameraStatus.permissionDenied => StateMessage(
      title: 'Camera needed',
      body: '$purpose $_private',
      actionLabel: 'Allow camera',
      onAction: onRetry,
    ),
    CameraStatus.permanentlyDenied => StateMessage(
      title: 'Camera is turned off for Ishara',
      body:
          'Turn on the camera for Ishara in your phone’s settings, then '
          'come back. Nothing from the camera is recorded or sent.',
      actionLabel: 'Open settings',
      onAction: () async {
        await openAppSettings();
        await onRetry();
      },
    ),
    CameraStatus.unavailable => StateMessage(
      title: 'Camera not available',
      body:
          'The front camera couldn’t be opened. Close other camera apps '
          'and try again.',
      actionLabel: 'Try again',
      onAction: onRetry,
    ),
    CameraStatus.starting || CameraStatus.ready => const SizedBox.shrink(),
  };
}
