import '../../../../core/error/result.dart';
import '../entities/sign.dart';

abstract interface class SignRepository {
  /// Every published sign, optionally only of one [kind] (`GET /signs`, all
  /// pages; letters before words). Cache-first: emits the cached list (if
  /// any), then the fresh one. If the refresh fails it emits the failure
  /// only when nothing was cached.
  Stream<Result<List<Sign>>> watchSigns({SignKind? kind});

  /// One sign by [slug] (`GET /signs/:slug`). Emits the cached list entry
  /// first (if any), then the fresh sign (with fresh media URLs). A sign
  /// the server doesn't know is a `NotFoundFailure`, even after a cached
  /// entry.
  Stream<Result<Sign>> watchSign(String slug);
}
