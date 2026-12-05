/// REST API settings from `--dart-define-from-file=env/dev.json` (see
/// `env/example.json`). Paths live in `ApiEndpoints`.
abstract final class ApiConfig {
  /// Serve `assets/mock_api/` fixtures instead of calling a server. **Off by
  /// default**: a plain `flutter run` uses the real backend ([realBaseUrl])
  /// with real sign-up, email codes and sessions. Turn it on for UI work
  /// without a backend.
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: false,
  );

  /// With the mock API on, send every call except `/auth/*` to the real
  /// server ([realBaseUrl]) while log-in and sign-up stay mocked. The mock
  /// tokens only work against a backend in `AUTH_MODE=dev` (one shared demo
  /// learner). Ignored when [useMockApi] is off. Tests never use it: they
  /// inject their own mock client.
  static const bool realApi = bool.fromEnvironment(
    'REAL_API',
    defaultValue: false,
  );

  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// Host the mock adapter pretends to be when no base URL is configured.
  static const String mockBaseUrl = 'https://mock.ishara.local/api/v1';

  /// The local backend as seen from the Android emulator (`10.0.2.2` is the
  /// host machine). On a USB phone run `adb reverse tcp:4000 tcp:4000` and
  /// pass `API_BASE_URL=http://localhost:4000/api/v1`. Cleartext HTTP is
  /// allowed in debug builds only.
  // static const String defaultRealBaseUrl = 'http://10.0.2.2:4000/api/v1'; // emulator
  static const String defaultRealBaseUrl =
      'http://192.168.1.70:4000/api/v1'; // real phone (same Wi-Fi)

  /// `API_BASE_URL`, or [defaultRealBaseUrl] when none is set. `/api/v1`
  /// is part of it.
  static String get realBaseUrl =>
      _configuredBaseUrl.isEmpty ? defaultRealBaseUrl : _configuredBaseUrl;

  /// What dio uses as `baseUrl`: [mockBaseUrl] with the mock API and no
  /// `API_BASE_URL`, otherwise [realBaseUrl].
  static String get baseUrl =>
      _configuredBaseUrl.isEmpty && useMockApi ? mockBaseUrl : realBaseUrl;

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
