// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dictionary_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [filteredDictionarySigns] under Devanagari-chart headings (see
/// [groupSigns]). With "A–Z" on, one untitled group in alphabetical order.

@ProviderFor(groupedDictionarySigns)
final groupedDictionarySignsProvider = GroupedDictionarySignsProvider._();

/// [filteredDictionarySigns] under Devanagari-chart headings (see
/// [groupSigns]). With "A–Z" on, one untitled group in alphabetical order.

final class GroupedDictionarySignsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SignGroup>>,
          AsyncValue<List<SignGroup>>,
          AsyncValue<List<SignGroup>>
        >
    with $Provider<AsyncValue<List<SignGroup>>> {
  /// [filteredDictionarySigns] under Devanagari-chart headings (see
  /// [groupSigns]). With "A–Z" on, one untitled group in alphabetical order.
  GroupedDictionarySignsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'groupedDictionarySignsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$groupedDictionarySignsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<SignGroup>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<SignGroup>> create(Ref ref) {
    return groupedDictionarySigns(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<SignGroup>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<SignGroup>>>(value),
    );
  }
}

String _$groupedDictionarySignsHash() =>
    r'b0ed49974ccd94957e6565055730803c855b592c';

/// All published signs, or only one [kind] (`GET /signs`, every page): the
/// cached list first, then the fresh one. Search, filters and sort run
/// locally over this list, so they are instant and work the same offline.

@ProviderFor(signs)
final signsProvider = SignsFamily._();

/// All published signs, or only one [kind] (`GET /signs`, every page): the
/// cached list first, then the fresh one. Search, filters and sort run
/// locally over this list, so they are instant and work the same offline.

final class SignsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sign>>,
          List<Sign>,
          Stream<List<Sign>>
        >
    with $FutureModifier<List<Sign>>, $StreamProvider<List<Sign>> {
  /// All published signs, or only one [kind] (`GET /signs`, every page): the
  /// cached list first, then the fresh one. Search, filters and sort run
  /// locally over this list, so they are instant and work the same offline.
  SignsProvider._({
    required SignsFamily super.from,
    required SignKind? super.argument,
  }) : super(
         retry: null,
         name: r'signsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signsHash();

  @override
  String toString() {
    return r'signsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Sign>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Sign>> create(Ref ref) {
    final argument = this.argument as SignKind?;
    return signs(ref, kind: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SignsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signsHash() => r'd5c56784279c8d0f3ecc1e35dee60e1d93408f06';

/// All published signs, or only one [kind] (`GET /signs`, every page): the
/// cached list first, then the fresh one. Search, filters and sort run
/// locally over this list, so they are instant and work the same offline.

final class SignsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Sign>>, SignKind?> {
  SignsFamily._()
    : super(
        retry: null,
        name: r'signsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// All published signs, or only one [kind] (`GET /signs`, every page): the
  /// cached list first, then the fresh one. Search, filters and sort run
  /// locally over this list, so they are instant and work the same offline.

  SignsProvider call({SignKind? kind}) =>
      SignsProvider._(argument: kind, from: this);

  @override
  String toString() => r'signsProvider';
}

/// Slugs of the signs the learner has learned through completed lessons
/// (`GET /me/learned-signs`): the cached set first, then the fresh one.
/// Dictionary and Practice unlock only these. Invalidated when a lesson is
/// recorded, so newly taught signs unlock at once.

@ProviderFor(learnedSignSlugs)
final learnedSignSlugsProvider = LearnedSignSlugsProvider._();

/// Slugs of the signs the learner has learned through completed lessons
/// (`GET /me/learned-signs`): the cached set first, then the fresh one.
/// Dictionary and Practice unlock only these. Invalidated when a lesson is
/// recorded, so newly taught signs unlock at once.

final class LearnedSignSlugsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          Stream<Set<String>>
        >
    with $FutureModifier<Set<String>>, $StreamProvider<Set<String>> {
  /// Slugs of the signs the learner has learned through completed lessons
  /// (`GET /me/learned-signs`): the cached set first, then the fresh one.
  /// Dictionary and Practice unlock only these. Invalidated when a lesson is
  /// recorded, so newly taught signs unlock at once.
  LearnedSignSlugsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'learnedSignSlugsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$learnedSignSlugsHash();

  @$internal
  @override
  $StreamProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Set<String>> create(Ref ref) {
    return learnedSignSlugs(ref);
  }
}

String _$learnedSignSlugsHash() => r'7e400a68bc7415cd9e247cac4590aab69582e3bb';

/// The search box text.

@ProviderFor(DictionaryQuery)
final dictionaryQueryProvider = DictionaryQueryProvider._();

/// The search box text.
final class DictionaryQueryProvider
    extends $NotifierProvider<DictionaryQuery, String> {
  /// The search box text.
  DictionaryQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dictionaryQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dictionaryQueryHash();

  @$internal
  @override
  DictionaryQuery create() => DictionaryQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$dictionaryQueryHash() => r'80fca73cf673d4bf1a021ad7367515d06e171236';

/// The search box text.

abstract class _$DictionaryQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The selected filter chip; null = "All".

@ProviderFor(DictionaryCategory)
final dictionaryCategoryProvider = DictionaryCategoryProvider._();

/// The selected filter chip; null = "All".
final class DictionaryCategoryProvider
    extends $NotifierProvider<DictionaryCategory, SignCategory?> {
  /// The selected filter chip; null = "All".
  DictionaryCategoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dictionaryCategoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dictionaryCategoryHash();

  @$internal
  @override
  DictionaryCategory create() => DictionaryCategory();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignCategory? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignCategory?>(value),
    );
  }
}

String _$dictionaryCategoryHash() =>
    r'5fb837eb9150ff22fcce9d5e87bf35c0ea5908b8';

/// The selected filter chip; null = "All".

abstract class _$DictionaryCategory extends $Notifier<SignCategory?> {
  SignCategory? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SignCategory?, SignCategory?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignCategory?, SignCategory?>,
              SignCategory?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The "A–Z" section action: alphabetical instead of curated order.

@ProviderFor(DictionarySortAlphabetical)
final dictionarySortAlphabeticalProvider =
    DictionarySortAlphabeticalProvider._();

/// The "A–Z" section action: alphabetical instead of curated order.
final class DictionarySortAlphabeticalProvider
    extends $NotifierProvider<DictionarySortAlphabetical, bool> {
  /// The "A–Z" section action: alphabetical instead of curated order.
  DictionarySortAlphabeticalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dictionarySortAlphabeticalProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dictionarySortAlphabeticalHash();

  @$internal
  @override
  DictionarySortAlphabetical create() => DictionarySortAlphabetical();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$dictionarySortAlphabeticalHash() =>
    r'c4b9f108abbdbe58298e9c2f0b887d760571065e';

/// The "A–Z" section action: alphabetical instead of curated order.

abstract class _$DictionarySortAlphabetical extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// [signs] after search, category filter and sort.

@ProviderFor(filteredDictionarySigns)
final filteredDictionarySignsProvider = FilteredDictionarySignsProvider._();

/// [signs] after search, category filter and sort.

final class FilteredDictionarySignsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sign>>,
          AsyncValue<List<Sign>>,
          AsyncValue<List<Sign>>
        >
    with $Provider<AsyncValue<List<Sign>>> {
  /// [signs] after search, category filter and sort.
  FilteredDictionarySignsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredDictionarySignsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredDictionarySignsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Sign>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Sign>> create(Ref ref) {
    return filteredDictionarySigns(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Sign>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Sign>>>(value),
    );
  }
}

String _$filteredDictionarySignsHash() =>
    r'9078de2c644b8fea2ad2a592cc063e194d453836';

/// One sign by slug (`GET /signs/:slug`): the cached list entry first, then
/// the fresh sign with fresh media URLs. Data null when there's no such sign.

@ProviderFor(signDetail)
final signDetailProvider = SignDetailFamily._();

/// One sign by slug (`GET /signs/:slug`): the cached list entry first, then
/// the fresh sign with fresh media URLs. Data null when there's no such sign.

final class SignDetailProvider
    extends $FunctionalProvider<AsyncValue<Sign?>, Sign?, Stream<Sign?>>
    with $FutureModifier<Sign?>, $StreamProvider<Sign?> {
  /// One sign by slug (`GET /signs/:slug`): the cached list entry first, then
  /// the fresh sign with fresh media URLs. Data null when there's no such sign.
  SignDetailProvider._({
    required SignDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'signDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$signDetailHash();

  @override
  String toString() {
    return r'signDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Sign?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Sign?> create(Ref ref) {
    final argument = this.argument as String;
    return signDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SignDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$signDetailHash() => r'225456c6891f00690b1a0c05bf06f8b694151084';

/// One sign by slug (`GET /signs/:slug`): the cached list entry first, then
/// the fresh sign with fresh media URLs. Data null when there's no such sign.

final class SignDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Sign?>, String> {
  SignDetailFamily._()
    : super(
        retry: null,
        name: r'signDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One sign by slug (`GET /signs/:slug`): the cached list entry first, then
  /// the fresh sign with fresh media URLs. Data null when there's no such sign.

  SignDetailProvider call(String slug) =>
      SignDetailProvider._(argument: slug, from: this);

  @override
  String toString() => r'signDetailProvider';
}
