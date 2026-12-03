// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recognition_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the fake camera plays (debug `/gallery` → Fake camera, and
/// `USE_FAKE_CAMERA` runs).

@ProviderFor(FakeCameraSettings)
final fakeCameraSettingsProvider = FakeCameraSettingsProvider._();

/// What the fake camera plays (debug `/gallery` → Fake camera, and
/// `USE_FAKE_CAMERA` runs).
final class FakeCameraSettingsProvider
    extends $NotifierProvider<FakeCameraSettings, FakeCameraScenario> {
  /// What the fake camera plays (debug `/gallery` → Fake camera, and
  /// `USE_FAKE_CAMERA` runs).
  FakeCameraSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fakeCameraSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fakeCameraSettingsHash();

  @$internal
  @override
  FakeCameraSettings create() => FakeCameraSettings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FakeCameraScenario value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FakeCameraScenario>(value),
    );
  }
}

String _$fakeCameraSettingsHash() =>
    r'5c01609b8058350ae2dcafe5226b12b02fb4ec2a';

/// What the fake camera plays (debug `/gallery` → Fake camera, and
/// `USE_FAKE_CAMERA` runs).

abstract class _$FakeCameraSettings extends $Notifier<FakeCameraScenario> {
  FakeCameraScenario build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FakeCameraScenario, FakeCameraScenario>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FakeCameraScenario, FakeCameraScenario>,
              FakeCameraScenario,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Real camera + MediaPipe + TFLite on an Android device, unless
/// `--dart-define=USE_FAKE_CAMERA=true`. Elsewhere (tests, desktop) the
/// scripted fakes run. Tests override this.

@ProviderFor(useRealRecognition)
final useRealRecognitionProvider = UseRealRecognitionProvider._();

/// Real camera + MediaPipe + TFLite on an Android device, unless
/// `--dart-define=USE_FAKE_CAMERA=true`. Elsewhere (tests, desktop) the
/// scripted fakes run. Tests override this.

final class UseRealRecognitionProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Real camera + MediaPipe + TFLite on an Android device, unless
  /// `--dart-define=USE_FAKE_CAMERA=true`. Elsewhere (tests, desktop) the
  /// scripted fakes run. Tests override this.
  UseRealRecognitionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'useRealRecognitionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$useRealRecognitionHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return useRealRecognition(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$useRealRecognitionHash() =>
    r'24c6b8ce8864beb37caa833b9dc7ea7b7004c87b';

/// The MediaPipe landmarker, created once: the plugin's `dispose` never frees
/// the native landmarker, so it is reused across camera screens.
///
/// GPU first (faster); phones without OpenGL ES 3.1 make MediaPipe's GPU
/// delegate fail at start-up, so it falls back to the CPU delegate.

@ProviderFor(handLandmarker)
final handLandmarkerProvider = HandLandmarkerProvider._();

/// The MediaPipe landmarker, created once: the plugin's `dispose` never frees
/// the native landmarker, so it is reused across camera screens.
///
/// GPU first (faster); phones without OpenGL ES 3.1 make MediaPipe's GPU
/// delegate fail at start-up, so it falls back to the CPU delegate.

final class HandLandmarkerProvider
    extends
        $FunctionalProvider<
          mp.HandLandmarkerPlugin,
          mp.HandLandmarkerPlugin,
          mp.HandLandmarkerPlugin
        >
    with $Provider<mp.HandLandmarkerPlugin> {
  /// The MediaPipe landmarker, created once: the plugin's `dispose` never frees
  /// the native landmarker, so it is reused across camera screens.
  ///
  /// GPU first (faster); phones without OpenGL ES 3.1 make MediaPipe's GPU
  /// delegate fail at start-up, so it falls back to the CPU delegate.
  HandLandmarkerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'handLandmarkerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$handLandmarkerHash();

  @$internal
  @override
  $ProviderElement<mp.HandLandmarkerPlugin> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  mp.HandLandmarkerPlugin create(Ref ref) {
    return handLandmarker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(mp.HandLandmarkerPlugin value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<mp.HandLandmarkerPlugin>(value),
    );
  }
}

String _$handLandmarkerHash() => r'adff2bb132f2ba7706934455481c8e8419269e2b';

/// The hand landmark source for a camera screen: the front camera through
/// MediaPipe, or a scripted fake replaying the synthetic scenario chosen in
/// `/gallery`. The camera is released when the screen goes away.

@ProviderFor(handLandmarkSource)
final handLandmarkSourceProvider = HandLandmarkSourceFamily._();

/// The hand landmark source for a camera screen: the front camera through
/// MediaPipe, or a scripted fake replaying the synthetic scenario chosen in
/// `/gallery`. The camera is released when the screen goes away.

final class HandLandmarkSourceProvider
    extends
        $FunctionalProvider<
          HandLandmarkSource,
          HandLandmarkSource,
          HandLandmarkSource
        >
    with $Provider<HandLandmarkSource> {
  /// The hand landmark source for a camera screen: the front camera through
  /// MediaPipe, or a scripted fake replaying the synthetic scenario chosen in
  /// `/gallery`. The camera is released when the screen goes away.
  HandLandmarkSourceProvider._({
    required HandLandmarkSourceFamily super.from,
    required CameraTarget super.argument,
  }) : super(
         retry: null,
         name: r'handLandmarkSourceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$handLandmarkSourceHash();

  @override
  String toString() {
    return r'handLandmarkSourceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<HandLandmarkSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HandLandmarkSource create(Ref ref) {
    final argument = this.argument as CameraTarget;
    return handLandmarkSource(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HandLandmarkSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HandLandmarkSource>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HandLandmarkSourceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$handLandmarkSourceHash() =>
    r'e1145f247b402095c9df53e9eb4b1887c9d6efad';

/// The hand landmark source for a camera screen: the front camera through
/// MediaPipe, or a scripted fake replaying the synthetic scenario chosen in
/// `/gallery`. The camera is released when the screen goes away.

final class HandLandmarkSourceFamily extends $Family
    with $FunctionalFamilyOverride<HandLandmarkSource, CameraTarget> {
  HandLandmarkSourceFamily._()
    : super(
        retry: null,
        name: r'handLandmarkSourceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The hand landmark source for a camera screen: the front camera through
  /// MediaPipe, or a scripted fake replaying the synthetic scenario chosen in
  /// `/gallery`. The camera is released when the screen goes away.

  HandLandmarkSourceProvider call(CameraTarget target) =>
      HandLandmarkSourceProvider._(argument: target, from: this);

  @override
  String toString() => r'handLandmarkSourceProvider';
}

/// The fingerspelling classifier, loaded once and kept (recognition.md):
/// the bundled TFLite model on device, the synthetic fake elsewhere.

@ProviderFor(letterClassifier)
final letterClassifierProvider = LetterClassifierProvider._();

/// The fingerspelling classifier, loaded once and kept (recognition.md):
/// the bundled TFLite model on device, the synthetic fake elsewhere.

final class LetterClassifierProvider
    extends
        $FunctionalProvider<
          AsyncValue<LetterClassifier>,
          LetterClassifier,
          FutureOr<LetterClassifier>
        >
    with $FutureModifier<LetterClassifier>, $FutureProvider<LetterClassifier> {
  /// The fingerspelling classifier, loaded once and kept (recognition.md):
  /// the bundled TFLite model on device, the synthetic fake elsewhere.
  LetterClassifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'letterClassifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$letterClassifierHash();

  @$internal
  @override
  $FutureProviderElement<LetterClassifier> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LetterClassifier> create(Ref ref) {
    return letterClassifier(ref);
  }
}

String _$letterClassifierHash() => r'cb5dfcee41c7b5b81f05680fed03bad605f24a7d';

@ProviderFor(signTemplateSource)
final signTemplateSourceProvider = SignTemplateSourceProvider._();

final class SignTemplateSourceProvider
    extends
        $FunctionalProvider<
          SignTemplateSource,
          SignTemplateSource,
          SignTemplateSource
        >
    with $Provider<SignTemplateSource> {
  SignTemplateSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signTemplateSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signTemplateSourceHash();

  @$internal
  @override
  $ProviderElement<SignTemplateSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SignTemplateSource create(Ref ref) {
    return signTemplateSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignTemplateSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignTemplateSource>(value),
    );
  }
}

String _$signTemplateSourceHash() =>
    r'e6501e5143c0a4b1f31603b29a14e9aa3ab012ac';

/// The movement letters' motion templates, by slug (empty if none bundled).
/// With the scripted fake camera (no movement scenarios) there are none, so
/// every letter goes through the fake classifier.

@ProviderFor(motionLetterTemplates)
final motionLetterTemplatesProvider = MotionLetterTemplatesProvider._();

/// The movement letters' motion templates, by slug (empty if none bundled).
/// With the scripted fake camera (no movement scenarios) there are none, so
/// every letter goes through the fake classifier.

final class MotionLetterTemplatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, SignTemplate>>,
          Map<String, SignTemplate>,
          FutureOr<Map<String, SignTemplate>>
        >
    with
        $FutureModifier<Map<String, SignTemplate>>,
        $FutureProvider<Map<String, SignTemplate>> {
  /// The movement letters' motion templates, by slug (empty if none bundled).
  /// With the scripted fake camera (no movement scenarios) there are none, so
  /// every letter goes through the fake classifier.
  MotionLetterTemplatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'motionLetterTemplatesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$motionLetterTemplatesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, SignTemplate>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, SignTemplate>> create(Ref ref) {
    return motionLetterTemplates(ref);
  }
}

String _$motionLetterTemplatesHash() =>
    r'ac3cca2e9684285fbc7b948301effd11f10a58c6';

/// A greeting's reference templates (null when the sign has none yet).

@ProviderFor(signTemplate)
final signTemplateProvider = SignTemplateFamily._();

/// A greeting's reference templates (null when the sign has none yet).

final class SignTemplateProvider
    extends
        $FunctionalProvider<
          AsyncValue<SignTemplate?>,
          SignTemplate?,
          FutureOr<SignTemplate?>
        >
    with $FutureModifier<SignTemplate?>, $FutureProvider<SignTemplate?> {
  /// A greeting's reference templates (null when the sign has none yet).
  SignTemplateProvider._({
    required SignTemplateFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'signTemplateProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signTemplateHash();

  @override
  String toString() {
    return r'signTemplateProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SignTemplate?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SignTemplate?> create(Ref ref) {
    final argument = this.argument as String;
    return signTemplate(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SignTemplateProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signTemplateHash() => r'9f577acd2edc14ae132857b550e12882612b7132';

/// A greeting's reference templates (null when the sign has none yet).

final class SignTemplateFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SignTemplate?>, String> {
  SignTemplateFamily._()
    : super(
        retry: null,
        name: r'signTemplateProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// A greeting's reference templates (null when the sign has none yet).

  SignTemplateProvider call(String signId) =>
      SignTemplateProvider._(argument: signId, from: this);

  @override
  String toString() => r'signTemplateProvider';
}
