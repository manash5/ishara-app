import '../../../../core/services/api/api_client.dart';
import '../../../../core/services/api/api_endpoints.dart';
import '../../../../core/services/api/api_response.dart';
import '../../domain/entities/sign.dart';
import '../models/sign_dto.dart';

/// `/signs` over the REST API. Throws `AppException`.
class SignRemoteDataSource {
  const SignRemoteDataSource(this._api);

  /// Signs per page the app asks for (the API allows up to 100).
  static const pageSize = 100;

  final ApiClient _api;

  /// One page of published signs, optionally only of one [kind] or
  /// [category] (their wire names). Unset filters are left out of the query.
  Future<ApiEnvelope<List<SignDto>>> fetchPage({
    int page = 1,
    SignKind? kind,
    SignCategory? category,
  }) async {
    final response = await _api.get(
      ApiEndpoints.getSigns,
      queryParameters: {
        'page': page,
        'limit': pageSize,
        if (kind != null) 'kind': kind.name,
        if (category != null) 'category': category.name,
      },
    );
    return ApiEnvelope.fromJson(
      response.data,
      (d) => [
        for (final s in d! as List) SignDto.fromJson(s as Map<String, dynamic>),
      ],
    );
  }

  /// Every page (with the same filters), in the API's order: letters before
  /// words, then the curated order.
  Future<List<SignDto>> fetchAll({
    SignKind? kind,
    SignCategory? category,
  }) async {
    final signs = <SignDto>[];
    for (var page = 1; ; page++) {
      final envelope = await fetchPage(
        page: page,
        kind: kind,
        category: category,
      );
      signs.addAll(envelope.data ?? const []);
      if (!(envelope.meta?.hasNextPage ?? false)) return signs;
    }
  }

  /// One sign (`GET /signs/:slug`).
  Future<SignDto> fetchSign(String slug) async {
    final response = await _api.get(ApiEndpoints.getSignBySlug(slug));
    return ApiEnvelope.fromJson(
      response.data,
      (d) => SignDto.fromJson(d! as Map<String, dynamic>),
    ).requireData;
  }

  /// Slugs of the signs the learner has learned (`GET /me/learned-signs`).
  Future<List<String>> fetchLearnedSlugs() async {
    final response = await _api.get(ApiEndpoints.learnedSigns);
    return ApiEnvelope.fromJson(
      response.data,
      (d) => [
        for (final s in (d! as Map<String, dynamic>)['slugs'] as List)
          s as String,
      ],
    ).requireData;
  }
}
