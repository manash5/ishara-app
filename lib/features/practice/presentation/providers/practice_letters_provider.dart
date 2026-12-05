import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../dictionary/domain/entities/sign.dart';
import '../../../dictionary/presentation/providers/dictionary_providers.dart';
import '../../../recognition/data/recognition_providers.dart';

part 'practice_letters_provider.g.dart';

/// The letters Practice can check with the camera, in the dictionary's order
/// (अ … ज्ञ): letters whose content says `recognitionMethod: classifier` and
/// that the bundled model knows, and movement letters (`dtw`) with a bundled
/// motion template. Only letters a finished lesson has taught
/// ([learnedSignSlugs]) are offered. Works offline: signs and the learned
/// set come from the cache, the model and templates are bundled.
@riverpod
Future<List<Sign>> practiceLetters(Ref ref) async {
  final signs = await ref.watch(signsProvider(kind: SignKind.letter).future);
  final learned = await ref.watch(learnedSignSlugsProvider.future);
  final classifier = await ref.watch(letterClassifierProvider.future);
  final motion = await ref.watch(motionLetterTemplatesProvider.future);
  final known = {
    for (final l in classifier.labels)
      if (l.isLetter) l.key,
  };
  return [
    for (final s in signs)
      if (learned.contains(s.slug) &&
          ((s.recognitionMethod == RecognitionMethod.classifier &&
                  known.contains(s.slug)) ||
              (s.recognitionMethod == RecognitionMethod.dtw &&
                  motion.containsKey(s.slug))))
        s,
  ];
}
