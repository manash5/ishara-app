// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'practice_letters_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The letters Practice can check with the camera: letters whose content says
/// `recognitionMethod: classifier` and that the bundled model knows, in the
/// dictionary's order (अ … ज्ञ). Works offline: signs come from the cache /
/// offline starter pack, the model is bundled.

@ProviderFor(practiceLetters)
final practiceLettersProvider = PracticeLettersProvider._();

/// The letters Practice can check with the camera: letters whose content says
/// `recognitionMethod: classifier` and that the bundled model knows, in the
/// dictionary's order (अ … ज्ञ). Works offline: signs come from the cache /
/// offline starter pack, the model is bundled.

final class PracticeLettersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sign>>,
          List<Sign>,
          FutureOr<List<Sign>>
        >
    with $FutureModifier<List<Sign>>, $FutureProvider<List<Sign>> {
  /// The letters Practice can check with the camera: letters whose content says
  /// `recognitionMethod: classifier` and that the bundled model knows, in the
  /// dictionary's order (अ … ज्ञ). Works offline: signs come from the cache /
  /// offline starter pack, the model is bundled.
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

String _$practiceLettersHash() => r'7345e235b1b4a840fceebf07abe0561514e13539';
