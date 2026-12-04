import '../../domain/entities/pending_verification.dart';

/// `data` of `POST /auth/register` (docs/api-contract.md → Auth):
/// `{ verificationRequired: true, email }`. No tokens until the email is
/// verified.
class RegisterResultDto {
  const RegisterResultDto({
    required this.verificationRequired,
    required this.email,
  });

  factory RegisterResultDto.fromJson(Map<String, dynamic> json) =>
      RegisterResultDto(
        verificationRequired: json['verificationRequired'] as bool? ?? true,
        email: json['email'] as String,
      );

  final bool verificationRequired;
  final String email;

  PendingVerification toEntity() => PendingVerification(email: email);
}
