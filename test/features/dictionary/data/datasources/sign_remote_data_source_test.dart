import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/error/app_exception.dart';
import 'package:ishara_app/core/services/api/api_client.dart';
import 'package:ishara_app/core/services/api/api_endpoints.dart';
import 'package:ishara_app/core/services/api/token_storage.dart';
import 'package:ishara_app/features/dictionary/data/datasources/sign_remote_data_source.dart';
import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_http_adapter.dart';
import '../../../../helpers/mock_api.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('query parameters', () {
    late _MockApiClient api;
    late List<Map<String, dynamic>> queries;

    setUp(() {
      api = _MockApiClient();
      queries = [];
      when(
        () => api.get(
          ApiEndpoints.getSigns,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer((invocation) async {
        final q =
            invocation.namedArguments[#queryParameters] as Map<String, dynamic>;
        queries.add(q);
        return Response(
          requestOptions: RequestOptions(),
          data: fixture(
            q['page'] == 2 ? 'signs/list_page2' : 'signs/list_page1',
          ),
        );
      });
    });

    test('fetchAll walks every page with the page size', () async {
      final signs = await SignRemoteDataSource(api).fetchAll();

      expect(signs, hasLength(11));
      expect(queries, [
        {'page': 1, 'limit': SignRemoteDataSource.pageSize},
        {'page': 2, 'limit': SignRemoteDataSource.pageSize},
      ]);
    });

    test(
      'kind and category are sent by wire name; unset ones are left out',
      () async {
        final source = SignRemoteDataSource(api);
        await source.fetchPage(
          kind: SignKind.letter,
          category: SignCategory.vowel,
        );
        await source.fetchPage();

        expect(queries.first, {
          'page': 1,
          'limit': SignRemoteDataSource.pageSize,
          'kind': 'letter',
          'category': 'vowel',
        });
        expect(queries.last, {
          'page': 1,
          'limit': SignRemoteDataSource.pageSize,
        });
      },
    );

    test('fetchSign calls /signs/:slug', () async {
      when(() => api.get(ApiEndpoints.getSignBySlug(FixtureIds.namasteSlug)))
          .thenAnswer(
            (_) async => Response(
              requestOptions: RequestOptions(),
              data: fixture('signs/get_200'),
            ),
          );
      final sign = await SignRemoteDataSource(api)
          .fetchSign(FixtureIds.namasteSlug);
      expect(sign.slug, 'namaste');
      expect(sign.meaningEn, 'Namaste');
    });
  });

  group('envelope unwrapping', () {
    late FakeHttpAdapter http;
    late SignRemoteDataSource source;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      http = FakeHttpAdapter((_) => envelope(const []));
      source = SignRemoteDataSource(
        ApiClient(
          tokenStorage: TokenStorage(),
          adapter: http,
          retryDelays: const [],
          enableLogging: false,
        ),
      );
    });

    ResponseBody page(int page, int totalPages, List<Object> data) => jsonBody({
      'status': 200,
      'success': true,
      'message': 'Signs fetched successfully',
      'data': data,
      'meta': {
        'page': page,
        'limit': 100,
        'total': 2,
        'totalPages': totalPages,
      },
    });

    Map<String, Object?> sign(String slug) => {
      'id': 'id-$slug',
      'slug': slug,
      'kind': 'letter',
      'category': 'vowel',
      'meaningEn': slug,
    };

    test('data and meta are unwrapped, and paging follows meta', () async {
      http.handler = (options) => options.uri.queryParameters['page'] == '1'
          ? page(1, 2, [sign('a')])
          : page(2, 2, [sign('aa')]);

      final signs = await source.fetchAll(kind: SignKind.letter);

      expect(signs.map((s) => s.slug), ['a', 'aa']);
      expect(http.to('/signs'), hasLength(2));
      expect(http.requests.first.uri.queryParameters['kind'], 'letter');
    });

    test('a single sign is unwrapped from data', () async {
      http.handler = (_) => envelope(sign('ka'));
      expect((await source.fetchSign('ka')).slug, 'ka');
      expect(http.requests.single.uri.path, endsWith('/signs/ka'));
    });

    test('a 404 error envelope throws NotFoundException', () {
      http.handler = (_) =>
          envelope(null, status: 404, message: 'Sign not found');
      expect(source.fetchSign('xyz'), throwsA(isA<NotFoundException>()));
    });

    test(
      'a 400 error envelope throws ValidationException with the message',
      () {
        http.handler = (_) => envelope(
          null,
          status: 400,
          message: 'kind: Invalid option: expected one of "letter"|"word"',
        );
        expect(
          source.fetchPage(),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('Invalid option'),
            ),
          ),
        );
      },
    );

    test('a 502 error envelope throws ServerException', () {
      http.handler = (_) =>
          envelope(null, status: 502, message: 'Media unavailable');
      expect(source.fetchAll(), throwsA(isA<ServerException>()));
    });

    test('a success envelope without data throws UnknownException', () {
      http.handler = (_) => envelope(null);
      expect(source.fetchSign('ka'), throwsA(isA<UnknownException>()));
    });

    test('a body that is not an envelope throws UnknownException', () {
      http.handler = (_) => jsonBody(const ['not', 'an', 'envelope']);
      expect(source.fetchSign('ka'), throwsA(isA<UnknownException>()));
    });
  });

  group('against the mock API', () {
    final source = SignRemoteDataSource(mockApiClient());

    test('fetches both pages in curated order (letters, then words)', () async {
      final signs = await source.fetchAll();
      expect(signs, hasLength(11));
      expect(signs.first.slug, 'a');
      expect(signs.last.slug, 'good_morning');
    });

    test('kind serves list_letters and list_words', () async {
      final letters = await source.fetchAll(kind: SignKind.letter);
      expect(letters.every((s) => s.kind == 'letter'), isTrue);
      expect(letters, hasLength(6));
      final words = await source.fetchAll(kind: SignKind.word);
      expect(words.every((s) => s.kind == 'word'), isTrue);
    });

    test('category serves list_category', () async {
      final signs = await source.fetchAll(category: SignCategory.greeting);
      expect(signs, isNotEmpty);
      expect(signs.every((s) => s.category == 'greeting'), isTrue);
    });

    test('a sign by slug', () async {
      expect((await source.fetchSign('ka')).glyph, 'क');
    });

    test('an unknown sign throws NotFoundException', () {
      expect(source.fetchSign('xyz'), throwsA(isA<NotFoundException>()));
    });
  });
}
