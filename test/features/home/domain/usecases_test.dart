import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/features/home/domain/repositories/home_repository.dart';
import 'package:movie_explorer/features/home/domain/usecases/get_trending_movies.dart';
import 'package:movie_explorer/features/home/domain/usecases/search_movies.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

import '../../../helpers/fixtures.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository repository;

  setUp(() => repository = MockHomeRepository());

  group('GetTrendingMovies', () {
    test('delegates to the repository', () async {
      final movies = [buildMovie()];
      when(
        () => repository.getTrendingMovies(),
      ).thenAnswer((_) async => right(movies));

      final result = await GetTrendingMovies(repository)();

      expect(result.getRight().toNullable(), movies);
      verify(() => repository.getTrendingMovies()).called(1);
    });
  });

  group('SearchMovies', () {
    test(
      'short-circuits blank queries without touching the repository',
      () async {
        final result = await SearchMovies(repository)('   ');

        expect(result.getRight().toNullable(), isEmpty);
        verifyNever(() => repository.searchMovies(any()));
      },
    );

    test('trims the query before delegating', () async {
      when(
        () => repository.searchMovies(any()),
      ).thenAnswer((_) async => right(<Movie>[]));

      await SearchMovies(repository)('  batman  ');

      verify(() => repository.searchMovies('batman')).called(1);
    });
  });
}
