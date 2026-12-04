import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/services/api/api_client.dart';
import '../../../../core/services/api/api_endpoints.dart';
import '../../../../core/services/api/api_response.dart';
import '../models/auth_session_dto.dart';
import '../models/register_result_dto.dart';

/// `/auth/*` over the REST API (docs/api-contract.md → Auth). Throws
/// `AppException`.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._api);

  final ApiClient _api;

  /// Label for this device in the learner's session list (`X-Device-Name`,
  /// ASCII). No model or IP: just the app and platform.
  static String get deviceName =>
      'Ishara app (${Platform.isIOS ? 'iOS' : 'Android'})';

  static Options get _signInOptions =>
      Options(headers: {'X-Device-Name': deviceName});

  /// Creates the account; the API emails a 6-digit code and returns no
  /// tokens until it is verified ([verifyEmail]).
  Future<RegisterResultDto> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await _api.post(
      ApiEndpoints.userRegister,
      data: {'email': email, 'password': password, 'displayName': displayName},
    );
    return ApiEnvelope.fromJson(
      response.data,
      (d) => RegisterResultDto.fromJson(d! as Map<String, dynamic>),
    ).requireData;
  }

  /// `POST /auth/verify-email`: the emailed code starts the session.
  Future<AuthSessionDto> verifyEmail({
    required String email,
    required String code,
  }) => _session(ApiEndpoints.verifyEmail, {'email': email, 'code': code});

  /// `POST /auth/resend-verification`: always 200 (429 when rate-limited).
  Future<void> resendVerification(String email) =>
      _api.post(ApiEndpoints.resendVerification, data: {'email': email});

  Future<AuthSessionDto> logIn({
    required String email,
    required String password,
  }) =>
      _session(ApiEndpoints.userLogin, {'email': email, 'password': password});

  Future<AuthSessionDto> signInWithGoogle(String idToken) =>
      _session(ApiEndpoints.googleLogin, {'idToken': idToken});

  Future<void> requestPasswordReset(String email) =>
      _api.post(ApiEndpoints.forgotPassword, data: {'email': email});

  Future<AuthSessionDto> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _session(ApiEndpoints.resetPassword, {
    'email': email,
    'code': code,
    'newPassword': newPassword,
  });

  /// Revokes [refreshToken] (`POST /auth/logout`, needs the access token).
  Future<void> logOut(String refreshToken) =>
      _api.post(ApiEndpoints.logout, data: {'refreshToken': refreshToken});

  Future<AuthSessionDto> _session(String path, Map<String, Object> body) async {
    final response = await _api.post(
      path,
      data: body,
      options: _signInOptions,
    );
    return ApiEnvelope.fromJson(
      response.data,
      (d) => AuthSessionDto.fromJson(d! as Map<String, dynamic>),
    ).requireData;
  }
}
