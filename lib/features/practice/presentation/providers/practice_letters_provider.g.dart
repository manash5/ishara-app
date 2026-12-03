// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'practice_letters_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The letters Practice can check with the camera, in the dictionary's order
/// (अ … ज्ञ): letters whose content says `recognitionMethod: classifier` and
/// that the bundled model knows, and movement letters (`dtw`) with a bundled
/// motion template. Works offline: signs come from the cache / offline
/// starter pack, the model and templates are bundled.

@ProviderFor(practiceLetters)
final practiceLettersProvider = PracticeLettersProvider._();

/// The letters Practice can check with the camera, in the dictionary's order
/// (अ … ज्ञ): letters whose content says `recognitionMethod: classifier` and
/// that the bundled model knows, and movement letters (`dtw`) with a bundled
/// motion template. Works offline: signs come from the cache / offline
/// starter pack, the model and templates are bundled.

final class PracticeLettersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sign>>,
          List<Sign>,
          FutureOr<List<Sign>>
        >
    with $FutureModifier<List<Sign>>, $FutureProvider<List<Sign>> {
  /// The letters Practice can check with the camera, in the dictionary's order
  /// (अ … ज्ञ): letters whose content says `recognitionMethod: classifier` and
  /// that the bundled model knows, and movement letters (`dtw`) with a bundled
  /// motion template. Works offline: signs come from the cache / offline
  /// starter pack, the model and templates are bundled.
  PracticeLettersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'practiceLettersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$practiceLettersHash();

  @$internal
  @override
  $FutureProviderElement<List<Sign>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<Sign>> create(Ref ref) {
    return practiceLetters(ref);
  }
}

String _$practiceLettersHash() => r'dc07043da19f6a5f4c31ed82dcc72c8db8b57bc2';
