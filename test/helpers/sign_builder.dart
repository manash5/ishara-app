import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';

/// A domain [Sign] with sensible defaults (a consonant letter, "ka").
Sign testSign({
  String id = 'id-ka',
  String slug = 'ka',
  SignKind kind = SignKind.letter,
  SignCategory category = SignCategory.consonant,
  LetterGroup? letterGroup = LetterGroup.kaVarga,
  String meaningEn = 'ka',
  String? glyph = 'क',
  String? howTo,
  SignVerification verification = SignVerification.placeholder,
  String? attribution,
  String? animationUrl,
  String? posterUrl,
  String? videoUrl,
}) => Sign(
  id: id,
  slug: slug,
  kind: kind,
  category: category,
  letterGroup: letterGroup,
  meaningEn: meaningEn,
  recognitionMethod: RecognitionMethod.none,
  verification: verification,
  glyph: glyph,
  howTo: howTo,
  attribution: attribution,
  animationUrl: animationUrl,
  posterUrl: posterUrl,
  videoUrl: videoUrl,
);

/// A greeting word ("Namaste") built with [testSign].
Sign testWord({
  String slug = 'namaste',
  String meaningEn = 'Namaste',
  SignCategory category = SignCategory.greeting,
}) => testSign(
  id: 'id-$slug',
  slug: slug,
  kind: SignKind.word,
  category: category,
  letterGroup: null,
  meaningEn: meaningEn,
  glyph: null,
);
