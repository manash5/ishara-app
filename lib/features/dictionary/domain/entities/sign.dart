import 'package:freezed_annotation/freezed_annotation.dart';

part 'sign.freezed.dart';

/// Fingerspelled letter or whole-word sign (`kind` in the API).
enum SignKind { letter, word }

/// Dictionary groupings shown as filter chips (Figma "13 Dictionary").
/// The API sends the wire [name]; letters are `vowel`/`consonant`, words
/// `greeting`/`etiquette`.
enum SignCategory {
  vowel('Vowels'),
  consonant('Consonants'),
  greeting('Greetings'),
  etiquette('Etiquette');

  const SignCategory(this.label);
  final String label;
}

/// Row of the Devanagari chart a letter belongs to (`letterGroup`).
enum LetterGroup {
  vowel,
  kaVarga,
  chaVarga,
  ttaVarga,
  taVarga,
  paVarga,
  yaVa,
  shaHa,
  conjunct,
}

/// How the app checks the learner's sign on-device.
enum RecognitionMethod { classifier, dtw, none }

/// How far a sign's text has been checked (CLAUDE.md content rule): only
/// [placeholder] is shown with the "pending verification" notice.
enum SignVerification { placeholder, checkedAgainstNdfn, deafReviewed }

/// One NSL sign (`GET /signs`, `GET /signs/:slug`). Owned by **dictionary**;
/// also used by lesson (signs learned).
///
/// [howTo] stays null until the text is verified against the NDFN NSL
/// dictionary. The three media URLs are short-lived (1 h) signed URLs —
/// never cache them.
@freezed
abstract class Sign with _$Sign {
  const Sign._();

  const factory Sign({
    required String id,

    /// Stable key used in routes and by `GET /signs/:slug`.
    required String slug,
    required SignKind kind,
    required SignCategory category,
    required String meaningEn,
    required RecognitionMethod recognitionMethod,
    required SignVerification verification,
    LetterGroup? letterGroup,
    String? glyph,
    String? meaningNe,
    String? howTo,
    String? recognitionKey,

    /// e.g. the NSL23 dataset credit (CC BY 4.0); shown on the detail page.
    String? attribution,
    String? animationUrl,
    String? posterUrl,
    String? videoUrl,
  }) = _Sign;

  /// What lists and headings show: letters as "क  ka", words as their meaning.
  String get title => glyph == null ? meaningEn : '$glyph  $meaningEn';

  /// [howTo] as numbered steps (one per line); empty until it is verified.
  List<String> get howToSteps => [
    for (final line in (howTo ?? '').split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
}
