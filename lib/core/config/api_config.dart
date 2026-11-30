/// REST API settings from `--dart-define-from-file=env/dev.json` (see
/// `env/example.json`). Paths live in `ApiEndpoints`.
abstract final class ApiConfig {
  /// Serve `assets/mock_api/` fixtures instead of calling a server.
  static const bool useMockApi = bool.fromEnvironment(
    'USE_MOCK_API',
    defaultValue: true,
  );

  /// With the mock API on, send only `/signs*` to the real server
  /// ([realBaseUrl]); everything else stays mocked. For checking the
  /// Dictionary against the local backend while auth/path/lessons don't
  /// exist there yet.
  static const bool realSigns = bool.fromEnvironment('REAL_SIGNS');

  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  /// Host the mock adapter pretends to be when no base URL is configured.
  static const String mockBaseUrl = 'https://mock.ishara.local/api/v1';

  /// The local backend as seen from the Android emulator (`10.0.2.2` is the
  /// host machine). On a USB phone run `adb reverse tcp:4000 tcp:4000` and
  /// pass `API_BASE_URL=http://localhost:4000/api/v1`. Cleartext HTTP is
  /// allowed in debug builds only.
  static const String defaultRealBaseUrl = 'http://10.0.2.2:4000/api/v1';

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
