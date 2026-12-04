// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camera_permission_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The OS permission on a device with the real camera; a fake that grants
/// on request elsewhere (tests, desktop, `USE_FAKE_CAMERA`). Tests override
/// this to script a refusal.

@ProviderFor(cameraPermissionService)
final cameraPermissionServiceProvider = CameraPermissionServiceProvider._();

/// The OS permission on a device with the real camera; a fake that grants
/// on request elsewhere (tests, desktop, `USE_FAKE_CAMERA`). Tests override
/// this to script a refusal.

final class CameraPermissionServiceProvider
    extends
        $FunctionalProvider<
          CameraPermissionService,
          CameraPermissionService,
          CameraPermissionService
        >
    with $Provider<CameraPermissionService> {
  /// The OS permission on a device with the real camera; a fake that grants
  /// on request elsewhere (tests, desktop, `USE_FAKE_CAMERA`). Tests override
  /// this to script a refusal.
  CameraPermissionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cameraPermissionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cameraPermissionServiceHash();

  @$internal
  @override
  $ProviderElement<CameraPermissionService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CameraPermissionService create(Ref ref) {
    return cameraPermissionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CameraPermissionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CameraPermissionService>(value),
    );
  }
}

String _$cameraPermissionServiceHash() =>
    r'06eacc30519dbed53323cd86443807bd0f5d22bc';
