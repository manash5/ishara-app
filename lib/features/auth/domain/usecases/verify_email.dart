import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Checks the emailed 6-digit code and signs the learner in.
class VerifyEmail {
  const VerifyEmail(this._repository);

  final AuthRepository _repository;

  static final _sixDigits = RegExp(r'^\d{6}$');

  Future<Result<AuthSession>> call({
    required String email,
    required String code,
  }) async {
    final trimmed = code.trim();
    if (!_sixDigits.hasMatch(trimmed)) {
      return const Err(
        ValidationFailure('Enter the 6-digit code from the email.'),
      );
    }
    return _repository.verifyEmail(email: email.trim(), code: trimmed);
  }
}
