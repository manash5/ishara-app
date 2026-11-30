// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signer_video_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The video plugin sits behind this so widget tests swap in a fake.

@ProviderFor(signerVideoBuilder)
final signerVideoBuilderProvider = SignerVideoBuilderProvider._();

/// The video plugin sits behind this so widget tests swap in a fake.

final class SignerVideoBuilderProvider
    extends
        $FunctionalProvider<
          SignerVideoBuilder,
          SignerVideoBuilder,
          SignerVideoBuilder
        >
    with $Provider<SignerVideoBuilder> {
  /// The video plugin sits behind this so widget tests swap in a fake.
  SignerVideoBuilderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signerVideoBuilderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signerVideoBuilderHash();

  @$internal
  @override
  $ProviderElement<SignerVideoBuilder> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SignerVideoBuilder create(Ref ref) {
    return signerVideoBuilder(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignerVideoBuilder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignerVideoBuilder>(value),
    );
  }
}

String _$signerVideoBuilderHash() =>
    r'cb32dd211ff42fca06dbfdd393823487c57c5a2d';
