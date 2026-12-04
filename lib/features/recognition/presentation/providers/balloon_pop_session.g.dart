// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'balloon_pop_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The recognition behind Balloon Pop (docs/game-rules.md → Camera
/// checkpoint): camera → normaliser → classifier → a [LetterMatcher] whose
/// target is `_other`, so every letter held above the threshold for the hold
/// time is reported once ("held other"); one that is on a balloon counts as
/// signed. Movement letters with a motion template are checked by a
/// [MotionLetterMatcher] each, only while their balloon is visible
/// ([setVisible]). Frames and landmarks stay in memory (privacy rule).
///
/// [slugsKey] is the balloon letters' slugs joined with `|`.

@ProviderFor(BalloonPopSession)
final balloonPopSessionProvider = BalloonPopSessionFamily._();

/// The recognition behind Balloon Pop (docs/game-rules.md → Camera
/// checkpoint): camera → normaliser → classifier → a [LetterMatcher] whose
/// target is `_other`, so every letter held above the threshold for the hold
/// time is reported once ("held other"); one that is on a balloon counts as
/// signed. Movement letters with a motion template are checked by a
/// [MotionLetterMatcher] each, only while their balloon is visible
/// ([setVisible]). Frames and landmarks stay in memory (privacy rule).
///
/// [slugsKey] is the balloon letters' slugs joined with `|`.
final class BalloonPopSessionProvider
    extends $NotifierProvider<BalloonPopSession, BalloonPopSessionState> {
  /// The recognition behind Balloon Pop (docs/game-rules.md → Camera
  /// checkpoint): camera → normaliser → classifier → a [LetterMatcher] whose
  /// target is `_other`, so every letter held above the threshold for the hold
  /// time is reported once ("held other"); one that is on a balloon counts as
  /// signed. Movement letters with a motion template are checked by a
  /// [MotionLetterMatcher] each, only while their balloon is visible
  /// ([setVisible]). Frames and landmarks stay in memory (privacy rule).
  ///
  /// [slugsKey] is the balloon letters' slugs joined with `|`.
  BalloonPopSessionProvider._({
    required BalloonPopSessionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'balloonPopSessionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$balloonPopSessionHash();

  @override
  String toString() {
    return r'balloonPopSessionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BalloonPopSession create() => BalloonPopSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BalloonPopSessionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BalloonPopSessionState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BalloonPopSessionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$balloonPopSessionHash() => r'06a8adfdb461c5c380406c54d27e527d6e4ea5a8';

/// The recognition behind Balloon Pop (docs/game-rules.md → Camera
/// checkpoint): camera → normaliser → classifier → a [LetterMatcher] whose
/// target is `_other`, so every letter held above the threshold for the hold
/// time is reported once ("held other"); one that is on a balloon counts as
/// signed. Movement letters with a motion template are checked by a
/// [MotionLetterMatcher] each, only while their balloon is visible
/// ([setVisible]). Frames and landmarks stay in memory (privacy rule).
///
/// [slugsKey] is the balloon letters' slugs joined with `|`.

final class BalloonPopSessionFamily extends $Family
    with
        $ClassFamilyOverride<
          BalloonPopSession,
          BalloonPopSessionState,
          BalloonPopSessionState,
          BalloonPopSessionState,
          String
        > {
  BalloonPopSessionFamily._()
    : super(
        retry: null,
        name: r'balloonPopSessionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The recognition behind Balloon Pop (docs/game-rules.md → Camera
  /// checkpoint): camera → normaliser → classifier → a [LetterMatcher] whose
  /// target is `_other`, so every letter held above the threshold for the hold
  /// time is reported once ("held other"); one that is on a balloon counts as
  /// signed. Movement letters with a motion template are checked by a
  /// [MotionLetterMatcher] each, only while their balloon is visible
  /// ([setVisible]). Frames and landmarks stay in memory (privacy rule).
  ///
  /// [slugsKey] is the balloon letters' slugs joined with `|`.

  BalloonPopSessionProvider call(String slugsKey) =>
      BalloonPopSessionProvider._(argument: slugsKey, from: this);

  @override
  String toString() => r'balloonPopSessionProvider';
}

/// The recognition behind Balloon Pop (docs/game-rules.md → Camera
/// checkpoint): camera → normaliser → classifier → a [LetterMatcher] whose
/// target is `_other`, so every letter held above the threshold for the hold
/// time is reported once ("held other"); one that is on a balloon counts as
/// signed. Movement letters with a motion template are checked by a
/// [MotionLetterMatcher] each, only while their balloon is visible
/// ([setVisible]). Frames and landmarks stay in memory (privacy rule).
///
/// [slugsKey] is the balloon letters' slugs joined with `|`.

abstract class _$BalloonPopSession extends $Notifier<BalloonPopSessionState> {
  late final _$args = ref.$arg as String;
  String get slugsKey => _$args;

  BalloonPopSessionState build(String slugsKey);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<BalloonPopSessionState, BalloonPopSessionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BalloonPopSessionState, BalloonPopSessionState>,
              BalloonPopSessionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
