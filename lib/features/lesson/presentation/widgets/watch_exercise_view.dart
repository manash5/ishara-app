import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/lesson_models.dart';
import 'exercise_prompt.dart';
import 'lesson_signs.dart';
import 'lesson_tip_card.dart';

/// Shown instead of a sign description that isn't verified yet (CLAUDE.md).
const watchDescriptionPending =
    'Description pending verification against the NDFN NSL dictionary.';

/// Figma "18 Watch & learn": a new sign's video, its description and a tip.
class WatchExerciseView extends StatelessWidget {
  const WatchExerciseView({super.key, required this.exercise});

  final WatchExercise exercise;

  @override
  Widget build(BuildContext context) {
    return ExerciseBody(
      children: [
        ExercisePrompt(
          eyebrow: exercise.eyebrow,
          title: exercise.title,
          subtitle: 'Watch closely, then try it yourself.',
        ),
        SignVideo(
          semanticLabel: 'Sign video: ${exercise.title}',
          initiallyMirrored: LessonSigns.of(context).mirror,
          video: lessonAnimation(
            context,
            exercise.signSlug,
            label: 'Animation of the sign ${exercise.title}',
          ),
        ),
        Text(
          exercise.description ?? watchDescriptionPending,
          style: context.textStyles.bodyMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        LessonTipCard(text: exercise.tip),
      ],
    );
  }
}
