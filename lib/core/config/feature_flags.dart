import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'feature_flags.g.dart';

/// Switches for features that aren't ready yet (`--dart-define`).
abstract final class FeatureFlags {
  /// Camera exercises (Sign it, Fingerspell) with on-device recognition.
  /// Off until camera detection ships: lessons then play each camera
  /// exercise's recognise fallback from the start.
  static const bool cameraExercises = bool.fromEnvironment('CAMERA_EXERCISES');

  /// Run recognition on the scripted synthetic camera and fake classifier
  /// even on a phone (emulators, demos without a hand).
  static const bool fakeCamera = bool.fromEnvironment('USE_FAKE_CAMERA');
}

/// [FeatureFlags.cameraExercises], as a provider so tests can switch it.
@Riverpod(keepAlive: true)
bool cameraExercisesEnabled(Ref ref) => FeatureFlags.cameraExercises;
