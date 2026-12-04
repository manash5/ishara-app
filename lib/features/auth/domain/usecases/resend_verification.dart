import '../../../../core/error/result.dart';
import '../repositories/auth_repository.dart';

/// Emails another verification code.
class ResendVerification {
  const ResendVerification(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(String email) =>
      _repository.resendVerification(email.trim());
}
