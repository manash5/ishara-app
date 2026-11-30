import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'feature_flags.g.dart';

/// Switches for features that aren't ready yet (`--dart-define`).
abstract final class FeatureFlags {
  /// Camera exercises (Sign it, Fingerspell) with on-device recognition.
  /// Off until camera detection ships: lessons then play each camera
  /// exercise's recognise fallback from the start.
  static const bool cameraExercises = bool.fromEnvironment('CAMERA_EXERCISES');
}

/// [FeatureFlags.cameraExercises], as a provider so tests can switch it.
@Riverpod(keepAlive: true)
bool cameraExercisesEnabled(Ref ref) => FeatureFlags.cameraExercises;
