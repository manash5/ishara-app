import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/features/dictionary/data/models/sign_dto.dart';
import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';

import '../../../../helpers/mock_api.dart';

/// The example item from the API contract (a letter, as the backend sends it).
const _ka = <String, dynamic>{
  'id': '33896254-7657-4a9e-866c-6aae1a77e6b6',
  'slug': 'ka',
  'kind': 'letter',
  'category': 'consonant',
  'letterGroup': 'ka_varga',
  'glyph': 'क',
  'meaningEn': 'ka',
  'meaningNe': null,
  'howTo': null,
  'recognitionMethod': 'none',
  'recognitionKey': 'ka',
  'verification': 'placeholder',
  'attribution': 'NSL23 dataset – Sunuwar, Borah & Kharga (2024), CC BY 4.0',
  'animationUrl':
      'https://x.supabase.co/signs/ka/animation-3f9c1a2b7e.webp?token=a',
  'posterUrl': 'https://x.supabase.co/signs/ka/poster-c1eec8f983.webp?token=b',
  'videoUrl': 'https://x.supabase.co/signs/ka/video-0267eeed58.mp4?token=c',
};

List<SignDto> _list(String name) => [
  for (final s in fixtureData<List<dynamic>>(name))
    SignDto.fromJson(s as Map<String, dynamic>),
];

void main() {
  group('the example item', () {
    final sign = SignDto.fromJson(_ka).toEntity();

    test('fromJson then toEntity maps every field', () {
      expect(sign.id, '33896254-7657-4a9e-866c-6aae1a77e6b6');
      expect(sign.slug, 'ka');
      expect(sign.kind, SignKind.letter);
      expect(sign.category, SignCategory.consonant);
      expect(sign.letterGroup, LetterGroup.kaVarga);
      expect(sign.glyph, 'क');
      expect(sign.meaningEn, 'ka');
      expect(sign.meaningNe, isNull);
      expect(sign.howTo, isNull);
      expect(sign.recognitionMethod, RecognitionMethod.none);
      expect(sign.recognitionKey, 'ka');
      expect(sign.verification, SignVerification.placeholder);
      expect(sign.attribution, startsWith('NSL23 dataset'));
      expect(sign.animationUrl, contains('animation-3f9c1a2b7e.webp'));
      expect(sign.posterUrl, contains('poster-'));
      expect(sign.videoUrl, contains('video-'));
    });

    test('title is the glyph and the English meaning', () {
      expect(sign.title, 'क  ka');
    });

    test('unverified text stays empty (no steps)', () {
      expect(sign.howToSteps, isEmpty);
    });
  });

  group('nullable and defaulted fields', () {
    test('a sign with every optional field null', () {
      final sign = SignDto.fromJson({
        'id': 'id',
        'slug': 'x',
        'kind': 'word',
        'category': 'vowel',
        'meaningEn': 'Namaste',
      }).toEntity();
      expect(sign.kind, SignKind.word);
      expect(sign.letterGroup, isNull);
      expect(sign.glyph, isNull);
      expect(sign.recognitionMethod, RecognitionMethod.none);
      expect(sign.verification, SignVerification.placeholder);
      expect(sign.animationUrl, isNull);
      expect(sign.title, 'Namaste');
    });

    test('every letter group maps', () {
      const groups = {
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
      groups.forEach((wire, group) {
        final dto = SignDto.fromJson({..._ka, 'letterGroup': wire});
        expect(dto.toEntity().letterGroup, group, reason: wire);
      });
    });

    test('verification and recognition values map', () {
      final checked = SignDto.fromJson({
        ..._ka,
        'verification': 'checked_against_ndfn',
        'recognitionMethod': 'dtw',
      }).toEntity();
      expect(checked.verification, SignVerification.checkedAgainstNdfn);
      expect(checked.recognitionMethod, RecognitionMethod.dtw);
      expect(
        SignDto.fromJson({..._ka, 'verification': 'deaf_reviewed'})
            .toEntity()
            .verification,
        SignVerification.deafReviewed,
      );
    });

    test('howTo becomes numbered steps, one per line', () {
      final sign = SignDto.fromJson({
        ..._ka,
        'howTo': 'Raise your hand.\n\n  Curl the fingers.  \n',
      }).toEntity();
      expect(sign.howToSteps, ['Raise your hand.', 'Curl the fingers.']);
    });
  });

  group('values the app does not know', () {
    test('an unknown kind or category throws (it cannot be shown)', () {
      expect(
        SignDto.fromJson({..._ka, 'kind': 'phrase'}).toEntity,
        throwsFormatException,
      );
      expect(
        SignDto.fromJson({..._ka, 'category': 'numbers'}).toEntity,
        throwsFormatException,
      );
    });

    test('the rest fall back to the most conservative value', () {
      final sign = SignDto.fromJson({
        ..._ka,
        'letterGroup': 'new_group',
        'recognitionMethod': 'quantum',
        'verification': 'approved_by_cat',
      }).toEntity();
      expect(sign.letterGroup, isNull);
      expect(sign.recognitionMethod, RecognitionMethod.none);
      expect(sign.verification, SignVerification.placeholder);
    });
  });

  group('mock fixtures', () {
    test('both list pages parse into 11 signs (letters, then words)', () {
      final signs = [
        ..._list('signs/list_page1'),
        ..._list('signs/list_page2'),
      ].map((s) => s.toEntity()).toList();

      expect(signs, hasLength(11));
      expect(signs.first.kind, SignKind.letter);
      expect(signs.first.glyph, 'अ');
      expect(signs.every((s) => s.kind == SignKind.letter), isTrue);
      expect(signs.where((s) => s.slug == 'ka').single.id, FixtureIds.ka);
    });

    test('the kind and category fixtures hold only that kind / category', () {
      expect(
        _list('signs/list_letters').map((s) => s.toEntity().kind).toSet(),
        {SignKind.letter},
      );
      expect(_list('signs/list_words'), isEmpty);
      expect(
        _list('signs/list_category').map((s) => s.toEntity().category).toSet(),
        {SignCategory.consonant},
      );
    });

    test('the detail fixture is क', () {
      final ka = SignDto.fromJson(
        fixtureData<Map<String, dynamic>>('signs/get_200'),
      ).toEntity();
      expect(ka.slug, FixtureIds.kaSlug);
      expect(ka.glyph, 'क');
      expect(ka.howTo, isNull);
    });

    test('a sign of a category the app does not teach is unsupported', () {
      final word = SignDto.fromJson({
        ...fixtureData<Map<String, dynamic>>('signs/get_200'),
        'kind': 'word',
        'category': 'greeting',
      });
      expect(word.isSupported, isFalse);
      expect(word.toEntity, throwsFormatException);
    });
  });

  test('round-trips through JSON', () {
    final dto = SignDto.fromJson(_ka);
    expect(SignDto.fromJson(dto.toJson()), dto);
  });
}
