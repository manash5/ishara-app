import 'package:flutter_test/flutter_test.dart';
import 'package:ishara_app/core/error/failure.dart';
import 'package:ishara_app/core/error/result.dart';
import 'package:ishara_app/features/dictionary/domain/entities/sign.dart';
import 'package:ishara_app/features/dictionary/domain/repositories/sign_repository.dart';
import 'package:ishara_app/features/dictionary/domain/usecases/watch_sign.dart';
import 'package:ishara_app/features/dictionary/domain/usecases/watch_signs.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/sign_builder.dart';

class _MockSignRepository extends Mock implements SignRepository {}

void main() {
  late _MockSignRepository repository;
  final ka = testSign();

  setUp(() => repository = _MockSignRepository());

  test('WatchSigns streams the repository list', () async {
    when(() => repository.watchSigns()).thenAnswer(
      (_) => Stream.fromIterable([
        Ok([ka]),
        const Ok(<Sign>[]),
      ]),
    );
    final results = await WatchSigns(repository)().toList();
    expect(results.map((r) => r.valueOrNull), [
      [ka],
      <Sign>[],
    ]);
  });

  test('WatchSigns passes the kind through', () async {
    when(() => repository.watchSigns(kind: SignKind.letter))
        .thenAnswer((_) => Stream.value(Ok([ka])));

    final results = await WatchSigns(repository)(kind: SignKind.letter)
        .toList();

    expect(results.single.valueOrNull, [ka]);
    verify(() => repository.watchSigns(kind: SignKind.letter)).called(1);
  });

  test('WatchSign streams one sign by slug, failures included', () async {
    when(() => repository.watchSign('ka')).thenAnswer(
      (_) => Stream.fromIterable([Ok(ka), const Err(NotFoundFailure())]),
    );
    final results = await WatchSign(repository)('ka').toList();
    expect(results.first.valueOrNull, ka);
    expect((results.last as Err).failure, isA<NotFoundFailure>());
  });
}
