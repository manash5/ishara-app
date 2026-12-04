import 'package:flutter/foundation.dart';

/// A new account waiting for its emailed 6-digit code (`POST
/// /auth/verify-email`). Nobody is signed in yet.
@immutable
class PendingVerification {
  const PendingVerification({required this.email});

  /// Where the code went (as the API normalised it).
  final String email;

  @override
  bool operator ==(Object other) =>
      other is PendingVerification && other.email == email;

  @override
  int get hashCode => email.hashCode;
}
