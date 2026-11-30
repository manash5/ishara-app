import 'package:flutter/foundation.dart';

import '../../domain/entities/sign.dart';

export '../../domain/entities/sign.dart';

/// One dictionary row: the domain [Sign].
typedef DictionarySign = Sign;

/// The Devanagari chart row a letter belongs to, as a list heading.
extension LetterGroupLabel on LetterGroup {
  String get label => switch (this) {
    LetterGroup.vowel => 'Vowels',
    LetterGroup.kaVarga => 'क-वर्ग',
    LetterGroup.chaVarga => 'च-वर्ग',
    LetterGroup.ttaVarga => 'ट-वर्ग',
    LetterGroup.taVarga => 'त-वर्ग',
    LetterGroup.paVarga => 'प-वर्ग',
    LetterGroup.yaVa => 'य–व',
    LetterGroup.shaHa => 'श–ह',
    LetterGroup.conjunct => 'Conjuncts',
  };
}

/// A heading and its signs in the Dictionary list.
@immutable
class SignGroup {
  const SignGroup(this.title, this.signs);

  final String title;
  final List<Sign> signs;
}

/// [signs] grouped like the Devanagari chart: letters by [LetterGroup] in
/// chart order (Vowels, क-वर्ग … Conjuncts), then words by category
/// (Greetings, Etiquette). Order inside a group is kept; empty groups are
/// left out. A letter without a group lands in a trailing "Other letters".
List<SignGroup> groupSigns(List<Sign> signs) {
  final groups = <SignGroup>[];
  void add(String title, Iterable<Sign> members) {
    final list = members.toList();
    if (list.isNotEmpty) groups.add(SignGroup(title, list));
  }

  final letters = signs.where((s) => s.kind == SignKind.letter);
  for (final group in LetterGroup.values) {
    add(group.label, letters.where((s) => s.letterGroup == group));
  }
  add('Other letters', letters.where((s) => s.letterGroup == null));
  final words = signs.where((s) => s.kind == SignKind.word);
  for (final category in SignCategory.values) {
    add(category.label, words.where((s) => s.category == category));
  }
  return groups;
}
