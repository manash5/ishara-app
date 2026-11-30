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

/// `REAL_SIGNS=true`: the mock API forwards only `/signs*` to the real
/// server; everything else is still served from the fixtures.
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
        signsPassthrough: real,
        signsBaseUrl: realBase,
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

  test('everything else is still served from the fixtures', () async {
    final response = await client.get(ApiEndpoints.health);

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

    test('mock mode keeps the mock host and does not forward signs', () {
      expect(ApiConfig.useMockApi, isTrue);
      expect(ApiConfig.realSigns, isFalse);
      expect(ApiConfig.baseUrl, ApiConfig.mockBaseUrl);
    });
  });
}
