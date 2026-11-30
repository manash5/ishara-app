import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../dictionary/data/models/sign_dto.dart';
import '../../../learn/data/models/path_dto.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/entities/lesson.dart';

part 'lesson_dto.freezed.dart';
part 'lesson_dto.g.dart';

/// `GET /lessons/:id` data: `{ lesson, exercises, signs }`.
@freezed
abstract class LessonDto with _$LessonDto {
  const LessonDto._();

  const factory LessonDto({
    required LessonSummaryDto lesson,
    required List<ExerciseDto> exercises,
    @Default([]) List<SignDto> signs,
  }) = _LessonDto;

  factory LessonDto.fromJson(Map<String, dynamic> json) =>
      _$LessonDtoFromJson(json);

  Lesson toEntity() => Lesson(
    id: lesson.id,
    summary: lesson.toEntity(),
    exercises: [for (final e in exercises) e.toEntity()],
    signs: [for (final s in signs) s.toEntity()],
  );
}

/// One exercise, discriminated by `type` (docs/api-contract.md → Exercise).
/// Descriptions and hints carry `verified: false` until checked against the
/// NDFN NSL dictionary.
@Freezed(unionKey: 'type')
sealed class ExerciseDto with _$ExerciseDto {
  const ExerciseDto._();

  @FreezedUnionValue('watch')
  const factory ExerciseDto.watch({
    required String signId,
    String? signSlug,
    required String title,
    String? description,
    required String tip,
    @Default(false) bool verified,
  }) = WatchExerciseDto;

  @FreezedUnionValue('recognise')
  const factory ExerciseDto.recognise({
    required String signId,
    String? signSlug,
    required List<String> options,
    required int answerIndex,
    @Default([]) List<String> optionSlugs,
  }) = RecogniseExerciseDto;

  @FreezedUnionValue('pickSign')
  const factory ExerciseDto.pickSign({
    required String signId,
    String? signSlug,
    required String meaning,
    required int answerIndex,
    @Default(4) int optionCount,
    @Default([]) List<String> optionSlugs,
  }) = PickSignExerciseDto;

  @FreezedUnionValue('matchPairs')
  const factory ExerciseDto.matchPairs({
    required String signId,
    String? signSlug,
    required List<String> words,
    required List<int> videoOrder,
    @Default([]) List<String> optionSlugs,
  }) = MatchPairsExerciseDto;

  @FreezedUnionValue('signIt')
  const factory ExerciseDto.signIt({
    required String signId,
    String? signSlug,
    required String title,
    required String almostChip,
    required String almostHint,
    required ExerciseDto fallback,
    @Default(false) bool verified,
  }) = SignItExerciseDto;

  @FreezedUnionValue('fingerspell')
  const factory ExerciseDto.fingerspell({
    required String signId,
    String? signSlug,
    required List<String> letters,
    required String meaning,
    required ExerciseDto fallback,
  }) = FingerspellExerciseDto;

  factory ExerciseDto.fromJson(Map<String, dynamic> json) =>
      _$ExerciseDtoFromJson(json);

  Exercise toEntity() => switch (this) {
    WatchExerciseDto(
      :final signId,
      :final signSlug,
      :final title,
      :final description,
      :final tip,
    ) =>
      WatchExercise(
        signId: signId,
        signSlug: signSlug,
        title: title,
        description: description,
        tip: tip,
      ),
    RecogniseExerciseDto(
      :final signId,
      :final signSlug,
      :final options,
      :final answerIndex,
      :final optionSlugs,
    ) =>
      RecogniseExercise(
        signId: signId,
        signSlug: signSlug,
        options: options,
        answerIndex: answerIndex,
        optionSlugs: optionSlugs,
      ),
    PickSignExerciseDto(
      :final signId,
      :final signSlug,
      :final meaning,
      :final answerIndex,
      :final optionCount,
      :final optionSlugs,
    ) =>
      PickSignExercise(
        signId: signId,
        signSlug: signSlug,
        meaning: meaning,
        answerIndex: answerIndex,
        optionCount: optionCount,
        optionSlugs: optionSlugs,
      ),
    MatchPairsExerciseDto(
      :final signId,
      :final signSlug,
      :final words,
      :final videoOrder,
      :final optionSlugs,
    ) =>
      MatchPairsExercise(
        signId: signId,
        signSlug: signSlug,
        words: words,
        videoOrder: videoOrder,
        optionSlugs: optionSlugs,
      ),
    SignItExerciseDto(
      :final signId,
      :final signSlug,
      :final title,
      :final almostChip,
      :final almostHint,
      :final fallback,
    ) =>
      SignItExercise(
        signId: signId,
        signSlug: signSlug,
        title: title,
        almostChip: almostChip,
        almostHint: almostHint,
        fallback: _recognise(fallback),
      ),
    FingerspellExerciseDto(
      :final signId,
      :final signSlug,
      :final letters,
      :final meaning,
      :final fallback,
    ) =>
      FingerspellExercise(
        signId: signId,
        signSlug: signSlug,
        letters: letters,
        meaning: meaning,
        fallback: _recognise(fallback),
      ),
  };

  /// Camera fallbacks must be recognise exercises (lessons-gamification.md).
  static RecogniseExercise _recognise(ExerciseDto dto) => switch (dto
      .toEntity()) {
    final RecogniseExercise e => e,
    _ => throw const FormatException('A camera fallback must be recognise.'),
  };
}
