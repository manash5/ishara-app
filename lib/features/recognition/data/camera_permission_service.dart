import 'package:permission_handler/permission_handler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'recognition_providers.dart';

part 'camera_permission_service.g.dart';

/// The OS camera permission, as the onboarding and camera screens need it.
enum CameraPermission {
  granted,

  /// Not granted yet, or refused once: asking again shows the OS dialog.
  denied,

  /// Refused for good ("Don't ask again", or restricted): only the system
  /// settings can turn it on.
  permanentlyDenied,
}

/// Asks the OS for the front camera (onboarding "08 Camera permission").
/// Only the permission: no frame is opened here.
abstract interface class CameraPermissionService {
  /// The current permission, without asking.
  Future<CameraPermission> status();

  /// Shows the OS permission dialog when it still can.
  Future<CameraPermission> request();

  /// Opens the app's page in the system settings.
  Future<void> openSettings();
}

/// The real permission through `permission_handler`.
class OsCameraPermissionService implements CameraPermissionService {
  const OsCameraPermissionService();

  static CameraPermission _of(PermissionStatus s) => s.isGranted || s.isLimited
      ? CameraPermission.granted
      : s.isPermanentlyDenied || s.isRestricted
      ? CameraPermission.permanentlyDenied
      : CameraPermission.denied;

  @override
  Future<CameraPermission> status() async =>
      _of(await Permission.camera.status);

  @override
  Future<CameraPermission> request() async =>
      _of(await Permission.camera.request());

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }
}

/// A scripted permission for tests and the fake camera: [request] answers
/// with [onRequest]; [openSettings] grants it when [settingsGrant] is set
/// (the learner turned it on and came back).
class FakeCameraPermissionService implements CameraPermissionService {
  FakeCameraPermissionService({
    this.current = CameraPermission.denied,
    this.onRequest = CameraPermission.granted,
    this.settingsGrant = true,
  });

  CameraPermission current;
  CameraPermission onRequest;
  bool settingsGrant;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<CameraPermission> status() async => current;

  @override
  Future<CameraPermission> request() async {
    requests++;
    // Like the OS: once refused for good, no dialog is shown.
    if (current != CameraPermission.permanentlyDenied) current = onRequest;
    return current;
  }

  @override
  Future<void> openSettings() async {
    settingsOpened++;
    if (settingsGrant) current = CameraPermission.granted;
  }
}

/// The OS permission on a device with the real camera; a fake that grants
/// on request elsewhere (tests, desktop, `USE_FAKE_CAMERA`). Tests override
/// this to script a refusal.
@Riverpod(keepAlive: true)
CameraPermissionService cameraPermissionService(Ref ref) =>
    ref.watch(useRealRecognitionProvider)
    ? const OsCameraPermissionService()
    : FakeCameraPermissionService();
