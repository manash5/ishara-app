/// Exercises of a lesson (lessons-gamification.md), as `GET /lessons/:id`
/// returns them. Owned by **lesson**. Pure Dart.
library;

import '../balloon_pop_game.dart';

export '../balloon_pop_game.dart' show BalloonLetter;

/// One exercise of a lesson (lessons-gamification.md). The player shows one
/// at a time — exercises are states, not routes.
sealed class Exercise {
  const Exercise({required this.signId, this.signSlug});

  /// The sign this exercise teaches or tests.
  final String signId;

  /// Its slug: the key into the lesson's signs (media). Null in old payloads.
  final String? signSlug;

  /// Figma prompt eyebrow (label/small, upper-cased by the style).
  String get eyebrow;

  bool get isCamera => false;
}

/// Figma 18: watch a new sign, then continue.
final class WatchExercise extends Exercise {
  const WatchExercise({
    required super.signId,
    super.signSlug,
    required this.title,
    required this.description,
    required this.tip,
  });

  final String title;

  /// How the sign is formed. Null until checked against the NDFN NSL
  /// dictionary (CLAUDE.md content rule) — the view shows a placeholder.
  final String? description;
  final String tip;

  @override
  String get eyebrow => 'New sign';
}

/// Figma 19/20: video → meaning (pick one text answer).
final class RecogniseExercise extends Exercise {
  const RecogniseExercise({
    required super.signId,
    super.signSlug,
    required this.options,
    required this.answerIndex,
    this.optionSlugs = const [],
  });

  final List<String> options;
  final int answerIndex;

  /// The sign each option names (same order as [options]); may be empty.
  final List<String> optionSlugs;

  String get answer => options[answerIndex];

  @override
  String get eyebrow => 'Recognise';
}

/// Figma 21: meaning → video (pick one of four sign videos).
final class PickSignExercise extends Exercise {
  const PickSignExercise({
    required super.signId,
    super.signSlug,
    required this.meaning,
    required this.answerIndex,
    this.optionCount = 4,
    this.optionSlugs = const [],
  });

  final String meaning;
  final int answerIndex;
  final int optionCount;

  /// The sign each video option shows; may be empty (placeholder videos).
  final List<String> optionSlugs;

  @override
  String get eyebrow => 'Pick the sign';
}

/// Figma 22: tap a word, then its sign video.
final class MatchPairsExercise extends Exercise {
  const MatchPairsExercise({
    required super.signId,
    super.signSlug,
    required this.words,
    required this.videoOrder,
    this.optionSlugs = const [],
  });

  /// Left column, top to bottom.
  final List<String> words;

  /// The sign of each word (same order as [words]); may be empty.
  final List<String> optionSlugs;

  /// Right column: `videoOrder[row]` is the index into [words] whose sign
  /// that video shows.
  final List<int> videoOrder;

  @override
  String get eyebrow => 'Match the pairs';
}

/// Camera exercises. "Can't use the camera now" swaps each for
/// [fallback], a recognise exercise on the same sign.
sealed class CameraExercise extends Exercise {
  const CameraExercise({
    required super.signId,
    super.signSlug,
    required this.fallback,
  });

  final RecogniseExercise fallback;

  @override
  bool get isCamera => true;
}

/// The camera checkpoint game (docs/game-rules.md → Camera checkpoint):
/// balloons carrying [letters] rise over the camera; signing a visible
/// letter pops it. Passing needs [passPops] pops before [duration] ends or
/// [maxEscapes] balloons escape.
final class BalloonPopExercise extends CameraExercise {
  const BalloonPopExercise({
    required super.signId,
    super.signSlug,
    required super.fallback,
    required this.letters,
    this.duration = const Duration(seconds: 60),
    this.maxEscapes = 3,
    this.passPops = 8,
  });

  final List<BalloonLetter> letters;
  final Duration duration;
  final int maxEscapes;
  final int passPops;

  @override
  String get eyebrow => 'Camera checkpoint';
}

/// Figma 25: fingerspell a word letter by letter (classifier).
final class FingerspellExercise extends CameraExercise {
  const FingerspellExercise({
    required super.signId,
    super.signSlug,
    required super.fallback,
    required this.letters,
    required this.meaning,
  });

  final List<String> letters;
  final String meaning;

  String get word => letters.join();

  @override
  String get eyebrow => 'Fingerspell';
}
