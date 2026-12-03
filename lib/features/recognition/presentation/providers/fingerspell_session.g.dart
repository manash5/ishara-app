// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fingerspell_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs fingerspelling for a lesson word (recognition.md): camera →
/// normaliser (dominant hand from the profile) → classifier → [LetterMatcher]
/// for the current letter. The word's letters are glyphs; the model's labels
/// map them to its keys. A movement letter with a bundled motion template is
/// checked by its motion ([MotionLetterMatcher]) instead.
///
/// [lettersKey] is the word's letters joined with `|`; empty = free spelling,
/// where every letter held above the threshold is just shown as accepted.

@ProviderFor(FingerspellSession)
final fingerspellSessionProvider = FingerspellSessionFamily._();

/// Runs fingerspelling for a lesson word (recognition.md): camera →
/// normaliser (dominant hand from the profile) → classifier → [LetterMatcher]
/// for the current letter. The word's letters are glyphs; the model's labels
/// map them to its keys. A movement letter with a bundled motion template is
/// checked by its motion ([MotionLetterMatcher]) instead.
///
/// [lettersKey] is the word's letters joined with `|`; empty = free spelling,
/// where every letter held above the threshold is just shown as accepted.
final class FingerspellSessionProvider
    extends $NotifierProvider<FingerspellSession, FingerspellState> {
  /// Runs fingerspelling for a lesson word (recognition.md): camera →
  /// normaliser (dominant hand from the profile) → classifier → [LetterMatcher]
  /// for the current letter. The word's letters are glyphs; the model's labels
  /// map them to its keys. A movement letter with a bundled motion template is
  /// checked by its motion ([MotionLetterMatcher]) instead.
  ///
  /// [lettersKey] is the word's letters joined with `|`; empty = free spelling,
  /// where every letter held above the threshold is just shown as accepted.
  FingerspellSessionProvider._({
    required FingerspellSessionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'fingerspellSessionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$fingerspellSessionHash();

  @override
  String toString() {
    return r'fingerspellSessionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  FingerspellSession create() => FingerspellSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FingerspellState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FingerspellState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FingerspellSessionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$fingerspellSessionHash() =>
    r'cb5960558b344e5de765014174aff74fdebf26cf';

/// Runs fingerspelling for a lesson word (recognition.md): camera →
/// normaliser (dominant hand from the profile) → classifier → [LetterMatcher]
/// for the current letter. The word's letters are glyphs; the model's labels
/// map them to its keys. A movement letter with a bundled motion template is
/// checked by its motion ([MotionLetterMatcher]) instead.
///
/// [lettersKey] is the word's letters joined with `|`; empty = free spelling,
/// where every letter held above the threshold is just shown as accepted.

final class FingerspellSessionFamily extends $Family
    with
        $ClassFamilyOverride<
          FingerspellSession,
          FingerspellState,
          FingerspellState,
          FingerspellState,
          String
        > {
  FingerspellSessionFamily._()
    : super(
        retry: null,
        name: r'fingerspellSessionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Runs fingerspelling for a lesson word (recognition.md): camera →
  /// normaliser (dominant hand from the profile) → classifier → [LetterMatcher]
  /// for the current letter. The word's letters are glyphs; the model's labels
  /// map them to its keys. A movement letter with a bundled motion template is
  /// checked by its motion ([MotionLetterMatcher]) instead.
  ///
  /// [lettersKey] is the word's letters joined with `|`; empty = free spelling,
  /// where every letter held above the threshold is just shown as accepted.

  FingerspellSessionProvider call(String lettersKey) =>
      FingerspellSessionProvider._(argument: lettersKey, from: this);

  @override
  String toString() => r'fingerspellSessionProvider';
}

/// Runs fingerspelling for a lesson word (recognition.md): camera →
/// normaliser (dominant hand from the profile) → classifier → [LetterMatcher]
/// for the current letter. The word's letters are glyphs; the model's labels
/// map them to its keys. A movement letter with a bundled motion template is
/// checked by its motion ([MotionLetterMatcher]) instead.
///
/// [lettersKey] is the word's letters joined with `|`; empty = free spelling,
/// where every letter held above the threshold is just shown as accepted.

abstract class _$FingerspellSession extends $Notifier<FingerspellState> {
  late final _$args = ref.$arg as String;
  String get lettersKey => _$args;

  FingerspellState build(String lettersKey);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FingerspellState, FingerspellState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FingerspellState, FingerspellState>,
              FingerspellState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
