// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recognition_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The on-device fingerspelling pipeline for one target letter at a time
/// (recognition.md): front camera → MediaPipe landmarks → normaliser spec v1
/// (x mirrored only for a left-handed learner) → TFLite on a background
/// isolate → [LetterMatcher] (probability smoothing + states). Movement
/// letters with a bundled motion template go to [MotionLetterMatcher]
/// instead (recording → DTW + motion check), in the same states.
///
/// While a frame is being classified the next ones are dropped, never
/// queued. The camera is released when the app is paused and when the screen
/// goes away. Frames and landmarks stay in memory only.

@ProviderFor(RecognitionController)
final recognitionControllerProvider = RecognitionControllerProvider._();

/// The on-device fingerspelling pipeline for one target letter at a time
/// (recognition.md): front camera → MediaPipe landmarks → normaliser spec v1
/// (x mirrored only for a left-handed learner) → TFLite on a background
/// isolate → [LetterMatcher] (probability smoothing + states). Movement
/// letters with a bundled motion template go to [MotionLetterMatcher]
/// instead (recording → DTW + motion check), in the same states.
///
/// While a frame is being classified the next ones are dropped, never
/// queued. The camera is released when the app is paused and when the screen
/// goes away. Frames and landmarks stay in memory only.
final class RecognitionControllerProvider
    extends $NotifierProvider<RecognitionController, LetterRecognitionState> {
  /// The on-device fingerspelling pipeline for one target letter at a time
  /// (recognition.md): front camera → MediaPipe landmarks → normaliser spec v1
  /// (x mirrored only for a left-handed learner) → TFLite on a background
  /// isolate → [LetterMatcher] (probability smoothing + states). Movement
  /// letters with a bundled motion template go to [MotionLetterMatcher]
  /// instead (recording → DTW + motion check), in the same states.
  ///
  /// While a frame is being classified the next ones are dropped, never
  /// queued. The camera is released when the app is paused and when the screen
  /// goes away. Frames and landmarks stay in memory only.
  RecognitionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recognitionControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recognitionControllerHash();

  @$internal
  @override
  RecognitionController create() => RecognitionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LetterRecognitionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LetterRecognitionState>(value),
    );
  }
}

String _$recognitionControllerHash() =>
    r'da0624e98fa71da944baf16a392db7bdd719a7b6';

/// The on-device fingerspelling pipeline for one target letter at a time
/// (recognition.md): front camera → MediaPipe landmarks → normaliser spec v1
/// (x mirrored only for a left-handed learner) → TFLite on a background
/// isolate → [LetterMatcher] (probability smoothing + states). Movement
/// letters with a bundled motion template go to [MotionLetterMatcher]
/// instead (recording → DTW + motion check), in the same states.
///
/// While a frame is being classified the next ones are dropped, never
/// queued. The camera is released when the app is paused and when the screen
/// goes away. Frames and landmarks stay in memory only.

abstract class _$RecognitionController
    extends $Notifier<LetterRecognitionState> {
  LetterRecognitionState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<LetterRecognitionState, LetterRecognitionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LetterRecognitionState, LetterRecognitionState>,
              LetterRecognitionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
