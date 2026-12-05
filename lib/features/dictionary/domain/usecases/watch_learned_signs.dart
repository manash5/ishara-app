import '../../../../core/error/result.dart';
import '../repositories/sign_repository.dart';

/// Slugs of the signs the learner has learned through completed lessons,
/// cached first then refreshed. Dictionary and Practice unlock only these.
class WatchLearnedSigns {
  const WatchLearnedSigns(this._repository);

  final SignRepository _repository;

  Stream<Result<Set<String>>> call() => _repository.watchLearnedSlugs();
}
