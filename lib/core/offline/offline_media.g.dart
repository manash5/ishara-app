// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_media.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The bundled starter pack. `main.dart` overrides it with the loaded
/// manifest; tests get [OfflineMedia.none] unless they override it.

@ProviderFor(offlineMedia)
final offlineMediaProvider = OfflineMediaProvider._();

/// The bundled starter pack. `main.dart` overrides it with the loaded
/// manifest; tests get [OfflineMedia.none] unless they override it.

final class OfflineMediaProvider
    extends $FunctionalProvider<OfflineMedia, OfflineMedia, OfflineMedia>
    with $Provider<OfflineMedia> {
  /// The bundled starter pack. `main.dart` overrides it with the loaded
  /// manifest; tests get [OfflineMedia.none] unless they override it.
  OfflineMediaProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'offlineMediaProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$offlineMediaHash();

  @$internal
  @override
  $ProviderElement<OfflineMedia> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OfflineMedia create(Ref ref) {
    return offlineMedia(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OfflineMedia value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OfflineMedia>(value),
    );
  }
}

String _$offlineMediaHash() => r'b336a7c704ff0b7c42db14b806beafb90ebaefd4';
