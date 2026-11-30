// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_flags.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [FeatureFlags.cameraExercises], as a provider so tests can switch it.

@ProviderFor(cameraExercisesEnabled)
final cameraExercisesEnabledProvider = CameraExercisesEnabledProvider._();

/// [FeatureFlags.cameraExercises], as a provider so tests can switch it.

final class CameraExercisesEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// [FeatureFlags.cameraExercises], as a provider so tests can switch it.
  CameraExercisesEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cameraExercisesEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cameraExercisesEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return cameraExercisesEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$cameraExercisesEnabledHash() =>
    r'af385f829702afa64bb1afba73d497fa26706a85';
