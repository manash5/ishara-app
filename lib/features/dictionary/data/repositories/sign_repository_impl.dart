import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/services/api/api_client.dart';
import '../../../../core/services/storage/hive_service.dart';
import '../../domain/entities/sign.dart';
import '../../domain/repositories/sign_repository.dart';
import '../datasources/sign_local_data_source.dart';
import '../datasources/sign_remote_data_source.dart';
import '../models/sign_dto.dart';

part 'sign_repository_impl.g.dart';

class SignRepositoryImpl implements SignRepository {
  const SignRepositoryImpl(this._remote, this._local);

  final SignRemoteDataSource _remote;
  final SignLocalDataSource _local;

  @override
  Stream<Result<List<Sign>>> watchSigns({SignKind? kind}) async* {
    final cached = (await _readCache())
        ?.where((s) => kind == null || s.kind == kind.name)
        .toList();
    if (cached != null) yield* _entities(cached);

    final fresh = await guard(() => _remote.fetchAll(kind: kind));
    switch (fresh) {
      case Ok(:final value):
        // Only the unfiltered list is cached, and a failed cache write must
        // not hide fresh data.
        if (kind == null) await guard(() => _local.writeSigns(value));
        yield* _entities(value);
      case Err(:final failure):
        if (cached == null) yield Err(failure);
    }
  }

  @override
  Stream<Result<Sign>> watchSign(String slug) async* {
    final cached = (await _readCache())
        ?.where((s) => s.slug == slug)
        .firstOrNull;
    if (cached != null) yield* _entity(cached);

    final fresh = await guard(() => _remote.fetchSign(slug));
    switch (fresh) {
      case Ok(:final value):
        yield* _entity(value);
      // The server no longer has it: say so even after a cached entry.
      case Err(failure: final NotFoundFailure failure):
        yield Err(failure);
      case Err(:final failure):
        if (cached == null) yield Err(failure);
    }
  }

  @override
  Stream<Result<Set<String>>> watchLearnedSlugs() async* {
    final cached = _readLearned();
    if (cached != null) yield Ok(cached);

    final fresh = await guard(
      () async => {...await _remote.fetchLearnedSlugs()},
    );
    switch (fresh) {
      case Ok(:final value):
        await guard(() => _local.writeLearned(value));
        yield Ok(value);
      case Err(:final failure):
        if (cached == null) yield Err(failure);
    }
  }

  @override
  Future<Result<void>> markLearnedLocally(Set<String> slugs) =>
      guard(() => _local.writeLearned({...?_readLearned(), ...slugs}));

  /// The cached learned set, or null when there is none or it can't be read.
  Set<String>? _readLearned() {
    try {
      return _local.readLearned()?.value;
    } catch (_) {
      return null;
    }
  }

  /// The cached list, or null when there is none or it can't be read.
  Future<List<SignDto>?> _readCache() async =>
      (await guard(() async => _local.readSigns()?.value)).valueOrNull;

  /// [dtos] as entities, without signs the app can't show (unknown
  /// category); a malformed sign is an [Err], not a throw.
  Stream<Result<List<Sign>>> _entities(List<SignDto> dtos) async* {
    yield guardSync(
      () => [
        for (final s in dtos)
          if (s.isSupported) s.toEntity(),
      ],
    );
  }

  Stream<Result<Sign>> _entity(SignDto dto) async* {
    yield guardSync(dto.toEntity);
  }
}

@Riverpod(keepAlive: true)
SignRepository signRepository(Ref ref) => SignRepositoryImpl(
  SignRemoteDataSource(ref.watch(apiClientProvider)),
  SignLocalDataSource(ref.watch(hiveServiceProvider)),
);
