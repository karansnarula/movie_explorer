import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/home/di.dart';
import 'package:movie_explorer/features/home/domain/usecases/get_trending_movies.dart';
import 'package:movie_explorer/features/home/domain/usecases/search_movies.dart';
import 'package:movie_explorer/features/home/presentation/providers/movie_search_provider.dart';
import 'package:movie_explorer/features/home/presentation/providers/trending_movies_provider.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

import '../../../helpers/fixtures.dart';

class MockGetTrendingMovies extends Mock implements GetTrendingMovies {}

class MockSearchMovies extends Mock implements SearchMovies {}

void main() {
  group('TrendingMovies notifier', () {
    late MockGetTrendingMovies useCase;
    late ProviderContainer container;

    setUp(() {
      useCase = MockGetTrendingMovies();
      container = ProviderContainer(
        // Mirrors main.dart: no automatic retry, errors surface immediately.
        retry: (retryCount, error) => null,
        overrides: [getTrendingMoviesProvider.overrideWithValue(useCase)],
      );
      addTearDown(container.dispose);
    });

    test('emits loading then data on success', () async {
      final movies = [buildMovie()];
      when(() => useCase()).thenAnswer((_) async => right(movies));

      final states = <AsyncValue<List<Movie>>>[];
      container.listen(
        trendingMoviesProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      expect(states.single, isA<AsyncLoading<List<Movie>>>());

      await container.read(trendingMoviesProvider.future);

      expect(states, hasLength(2));
      expect(states.last.value, movies);
    });

    test('surfaces the typed Failure through AsyncError', () async {
      when(
        () => useCase(),
      ).thenAnswer((_) async => left(const UnauthorizedFailure()));

      // A live subscription keeps the autoDispose provider mounted, exactly
      // like a watching widget would.
      final subscription = container.listen(
        trendingMoviesProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await expectLater(
        container.read(trendingMoviesProvider.future),
        throwsA(isA<UnauthorizedFailure>()),
      );

      final state = container.read(trendingMoviesProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<UnauthorizedFailure>());
    });
  });

  group('searchResults', () {
    late MockSearchMovies useCase;
    late ProviderContainer container;

    setUp(() {
      useCase = MockSearchMovies();
      container = ProviderContainer(
        retry: (retryCount, error) => null,
        overrides: [
          searchMoviesProvider.overrideWithValue(useCase),
          // Zero debounce keeps the tests synchronous-ish and fast.
          searchDebounceDurationProvider.overrideWithValue(Duration.zero),
        ],
      );
      addTearDown(container.dispose);
    });

    // Keeps the autoDispose provider mounted across awaits, standing in for
    // the widget that would be watching it in production.
    void keepMounted() {
      final subscription = container.listen(searchResultsProvider, (_, _) {});
      addTearDown(subscription.close);
    }

    test(
      'returns empty without calling the use case for a blank query',
      () async {
        final results = await container.read(searchResultsProvider.future);

        expect(results, isEmpty);
        verifyZeroInteractions(useCase);
      },
    );

    test('fetches results for the current query', () async {
      final movies = [buildMovie(title: 'Batman Begins')];
      when(() => useCase(any())).thenAnswer((_) async => right(movies));

      container.read(searchQueryProvider.notifier).update('batman');
      keepMounted();

      final results = await container.read(searchResultsProvider.future);

      expect(results, movies);
      verify(() => useCase('batman')).called(1);
    });

    test('only the final query of a burst reaches the use case', () async {
      when(
        () => useCase(any()),
      ).thenAnswer((_) async => right(<Movie>[]));

      // Simulates rapid typing: each update supersedes the previous build
      // before its debounce window elapses.
      container.read(searchQueryProvider.notifier)
        ..update('b')
        ..update('ba')
        ..update('batman');
      keepMounted();

      await container.read(searchResultsProvider.future);

      verify(() => useCase('batman')).called(1);
      verifyNever(() => useCase('b'));
      verifyNever(() => useCase('ba'));
    });

    test('surfaces search failures as AsyncError', () async {
      when(
        () => useCase(any()),
      ).thenAnswer((_) async => left(const ServerFailure(statusCode: 500)));

      container.read(searchQueryProvider.notifier).update('batman');
      keepMounted();

      await expectLater(
        container.read(searchResultsProvider.future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
