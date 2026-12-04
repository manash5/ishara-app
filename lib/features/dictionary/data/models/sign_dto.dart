import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/sign.dart';

part 'sign_dto.freezed.dart';
part 'sign_dto.g.dart';

/// Sign JSON (docs/api-contract.md → Sign). Enums stay strings here;
/// [toEntity] maps them.
@freezed
abstract class SignDto with _$SignDto {
  const SignDto._();

  const factory SignDto({
    required String id,
    required String slug,
    required String kind,
    required String category,
    required String meaningEn,
    String? letterGroup,
    String? glyph,
    String? meaningNe,
    String? howTo,
    @Default('none') String recognitionMethod,
    String? recognitionKey,
    @Default('placeholder') String verification,
    String? attribution,
    String? animationUrl,
    String? posterUrl,
    String? videoUrl,
  }) = _SignDto;

  factory SignDto.fromJson(Map<String, dynamic> json) =>
      _$SignDtoFromJson(json);

  /// Whether the app can show this sign (known `kind` and `category`). Lists
  /// skip the others, e.g. deferred word categories.
  bool get isSupported =>
      SignKind.values.any((v) => v.name == kind) &&
      SignCategory.values.any((v) => v.name == category);

  /// Throws [FormatException] for a `kind` or `category` the app doesn't
  /// know (it can't be shown; see [isSupported]); other unknown values fall back to the most
  /// conservative one (`none`, `placeholder`, no group).
  Sign toEntity() => Sign(
    id: id,
    slug: slug,
    kind: _required(SignKind.values, kind, 'kind'),
    category: _required(SignCategory.values, category, 'category'),
    letterGroup: letterGroup == null ? null : _letterGroups[letterGroup],
    glyph: glyph,
    meaningEn: meaningEn,
    meaningNe: meaningNe,
    howTo: howTo,
    recognitionMethod: _lenient(
      RecognitionMethod.values,
      recognitionMethod,
      RecognitionMethod.none,
    ),
    recognitionKey: recognitionKey,
    verification: _verifications[verification] ?? SignVerification.placeholder,
    attribution: attribution,
    animationUrl: animationUrl,
    posterUrl: posterUrl,
    videoUrl: videoUrl,
  );

  static const _letterGroups = {
    'vowel': LetterGroup.vowel,
    'ka_varga': LetterGroup.kaVarga,
    'cha_varga': LetterGroup.chaVarga,
    'tta_varga': LetterGroup.ttaVarga,
    'ta_varga': LetterGroup.taVarga,
    'pa_varga': LetterGroup.paVarga,
    'ya_va': LetterGroup.yaVa,
    'sha_ha': LetterGroup.shaHa,
    'conjunct': LetterGroup.conjunct,
  };

  static const _verifications = {
    'placeholder': SignVerification.placeholder,
    'checked_against_ndfn': SignVerification.checkedAgainstNdfn,
    'deaf_reviewed': SignVerification.deafReviewed,
  };

  static T _required<T extends Enum>(
    List<T> values,
    String wire,
    String field,
  ) {
    for (final v in values) {
      if (v.name == wire) return v;
    }
    throw FormatException('Unknown sign $field "$wire"');
  }

  static T _lenient<T extends Enum>(List<T> values, String wire, T fallback) {
    for (final v in values) {
      if (v.name == wire) return v;
    }
    return fallback;
  }
}
