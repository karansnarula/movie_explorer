import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/detail/domain/repositories/detail_repository.dart';
import 'package:movie_explorer/features/detail/domain/usecases/get_movie_detail_page.dart';

import '../../../helpers/fixtures.dart';

class MockDetailRepository extends Mock implements DetailRepository {}

void main() {
  late MockDetailRepository repository;
  late GetMovieDetailPage useCase;

  setUp(() {
    repository = MockDetailRepository();
    useCase = GetMovieDetailPage(repository);

    when(
      () => repository.getMovieDetail(any()),
    ).thenAnswer((_) async => right(buildMovieDetail()));
    when(
      () => repository.getCredits(any()),
    ).thenAnswer((_) async => right([buildCastMember()]));
    when(
      () => repository.getTrailers(any()),
    ).thenAnswer((_) async => right([buildTrailer()]));
    when(
      () => repository.getSimilar(any()),
    ).thenAnswer((_) async => right([buildMovie()]));
  });

  test('assembles the full page when everything succeeds', () async {
    final result = await useCase(1);

    final page = result.getRight().toNullable()!;
    expect(page.detail.title, 'Inception');
    expect(page.cast, hasLength(1));
    expect(page.trailers, hasLength(1));
    expect(page.similar, hasLength(1));
  });

  test('fails the page when the detail itself fails', () async {
    when(
      () => repository.getMovieDetail(any()),
    ).thenAnswer((_) async => left(const NotFoundFailure()));

    final result = await useCase(1);

    expect(result.getLeft().toNullable(), isA<NotFoundFailure>());
  });

  test('degrades secondary sections to empty instead of failing', () async {
    when(
      () => repository.getCredits(any()),
    ).thenAnswer((_) async => left(const ServerFailure()));
    when(
      () => repository.getTrailers(any()),
    ).thenAnswer((_) async => left(const TimeoutFailure()));
    when(
      () => repository.getSimilar(any()),
    ).thenAnswer((_) async => left(const UnknownFailure()));

    final result = await useCase(1);

    final page = result.getRight().toNullable()!;
    expect(page.detail.title, 'Inception');
    expect(page.cast, isEmpty);
    expect(page.trailers, isEmpty);
    expect(page.similar, isEmpty);
  });
}
