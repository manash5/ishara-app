import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/config/api_config.dart';
import 'package:ishara_app/core/services/api/api_client.dart';
import 'package:ishara_app/core/services/api/api_endpoints.dart';
import 'package:ishara_app/core/services/api/mock_api_adapter.dart';
import 'package:ishara_app/core/services/api/mock_api_settings.dart';
import 'package:ishara_app/core/services/api/token_storage.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/mock_api.dart';

/// `REAL_API=true`: the mock API forwards everything except `/auth/*` to
/// the real server; log-in and tokens are still served from the fixtures.
void main() {
  const realBase = 'http://localhost:4000/api/v1';
  late FakeHttpAdapter real;
  late ApiClient client;
  var simulation = MockApiSimulation.none;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    simulation = MockApiSimulation.none;
    real = FakeHttpAdapter(
      (_) => envelope([
        {
          'id': 'real-1',
          'slug': 'a',
          'kind': 'letter',
          'category': 'vowel',
          'meaningEn': 'a',
        },
      ]),
    );
    client = ApiClient(
      tokenStorage: TokenStorage(),
      adapter: MockApiAdapter(
        simulation: () => simulation,
        bundle: FixtureBundle(),
        latency: Duration.zero,
        realPassthrough: real,
        realBaseUrl: realBase,
      ),
      retryDelays: const [],
      enableLogging: false,
    );
  });

  test('/signs goes to the real server at the real base URL', () async {
    final response = await client.get(
      ApiEndpoints.getSigns,
      queryParameters: {'kind': 'letter', 'limit': 100},
    );

    expect(((response.data as Map)['data'] as List).single['id'], 'real-1');
    final sent = real.requests.single;
    expect(sent.uri.toString(), '$realBase/signs?kind=letter&limit=100');
  });

  test('/signs/:slug is forwarded too', () async {
    await client.get(ApiEndpoints.getSignBySlug('ka'));

    expect(real.requests.single.uri.toString(), '$realBase/signs/ka');
  });

  test(
    "the learner's data (path, lessons, me) goes to the real server too",
    () async {
      await client.get(ApiEndpoints.getPath);
      await client.get(ApiEndpoints.getProfile);
      await client.get(ApiEndpoints.getLessonById('l1'));

      expect(real.requests.map((r) => r.uri.toString()), [
        '$realBase/path',
        '$realBase/me',
        '$realBase/lessons/l1',
      ]);
    },
  );

  test('auth stays mocked', () async {
    final response = await client.post(
      ApiEndpoints.userLogin,
      data: {'email': 'learner@ishara.test', 'password': 'password123'},
    );

    expect((response.data as Map)['success'], isTrue);
    expect(real.requests, isEmpty);
  });

  test('a simulated offline mode still applies to /signs', () async {
    simulation = MockApiSimulation.offline;

    await expectLater(client.get(ApiEndpoints.getSigns), throwsA(anything));
    expect(real.requests, isEmpty);
  });

  group('ApiConfig defaults (no dart-defines)', () {
    test('the emulator reaches the host backend at 10.0.2.2:4000/api/v1', () {
      expect(ApiConfig.defaultRealBaseUrl, 'http://10.0.2.2:4000/api/v1');
      expect(ApiConfig.realBaseUrl, ApiConfig.defaultRealBaseUrl);
    });

    test('a plain run uses the real backend for everything, auth included',
        () {
      // No mock adapter: a plain `flutter run` / Run button signs up, gets
      // the email code and keeps a real session on the local backend.
      expect(ApiConfig.useMockApi, isFalse);
      expect(ApiConfig.realApi, isFalse);
    });
  });
}
