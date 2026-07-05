import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/constants/movie_category.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/network/network_info.dart';
import 'package:movie_explorer/features/home/data/datasources/home_local_data_source.dart';
import 'package:movie_explorer/features/home/data/datasources/home_remote_data_source.dart';
import 'package:movie_explorer/features/home/data/repositories/home_repository_impl.dart';
import 'package:movie_explorer/shared/database/app_database.dart';

import '../../../helpers/fixtures.dart';

class MockRemote extends Mock implements HomeRemoteDataSource {}

class MockLocal extends Mock implements HomeLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

DioException _timeout() => DioException(
  requestOptions: RequestOptions(path: '/trending/movie/week'),
  type: DioExceptionType.connectionTimeout,
);

void main() {
  late MockRemote remote;
  late MockLocal local;
  late MockNetworkInfo networkInfo;
  late HomeRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(MovieCategory.trending);
  });

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    networkInfo = MockNetworkInfo();
    repository = HomeRepositoryImpl(
      remote: remote,
      local: local,
      networkInfo: networkInfo,
    );
  });

  void givenOnline({required bool isOnline}) => when(
    () => networkInfo.isConnected,
  ).thenAnswer((_) async => isOnline);

  void givenCache(List<CachedMovie> rows) => when(
    () => local.getCachedMovies(any()),
  ).thenAnswer((_) async => rows);

  group('getTrendingMovies — online', () {
    setUp(() => givenOnline(isOnline: true));

    test('returns fresh movies and refreshes the cache', () async {
      when(
        () => remote.getTrendingMovies(),
      ).thenAnswer((_) async => buildMoviePage());
      when(
        () => local.cacheMovies(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.getTrendingMovies();

      final movies = result.getRight().toNullable();
      expect(movies, hasLength(1));
      expect(movies!.single.title, 'Inception');
      verify(
        () => local.cacheMovies(MovieCategory.trending, any()),
      ).called(1);
    });

    test('a failing cache write does not fail the fetch', () async {
      when(
        () => remote.getTrendingMovies(),
      ).thenAnswer((_) async => buildMoviePage());
      when(
        () => local.cacheMovies(any(), any()),
      ).thenThrow(Exception('disk full'));

      final result = await repository.getTrendingMovies();

      expect(result.isRight(), isTrue);
    });

    test('falls back to cache when the request fails in flight', () async {
      when(() => remote.getTrendingMovies()).thenThrow(_timeout());
      givenCache([buildCachedMovie(title: 'Cached Movie')]);

      final result = await repository.getTrendingMovies();

      expect(
        result.getRight().toNullable()!.single.title,
        'Cached Movie',
      );
    });

    test('surfaces the mapped failure when the cache is also empty', () async {
      when(() => remote.getTrendingMovies()).thenThrow(_timeout());
      givenCache(const []);

      final result = await repository.getTrendingMovies();

      expect(result.getLeft().toNullable(), isA<TimeoutFailure>());
    });

    test('a broken cache surfaces the original network failure', () async {
      when(() => remote.getTrendingMovies()).thenThrow(_timeout());
      when(
        () => local.getCachedMovies(any()),
      ).thenThrow(Exception('corrupt db'));

      final result = await repository.getTrendingMovies();

      expect(result.getLeft().toNullable(), isA<TimeoutFailure>());
    });
  });

  group('getTrendingMovies — offline', () {
    setUp(() => givenOnline(isOnline: false));

    test('serves the cache without touching the network', () async {
      givenCache([buildCachedMovie()]);

      final result = await repository.getTrendingMovies();

      expect(result.getRight().toNullable(), hasLength(1));
      verifyZeroInteractions(remote);
    });

    test('returns NetworkFailure when the cache is empty', () async {
      givenCache(const []);

      final result = await repository.getTrendingMovies();

      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  group('searchMovies', () {
    test('returns mapped entities on success', () async {
      when(() => remote.searchMovies(any())).thenAnswer(
        (_) async => buildMoviePage(
          results: [buildMovieDto(title: 'Batman Begins')],
        ),
      );

      final result = await repository.searchMovies('batman');

      expect(
        result.getRight().toNullable()!.single.title,
        'Batman Begins',
      );
    });

    test('maps DioExceptions through mapDioError', () async {
      when(() => remote.searchMovies(any())).thenThrow(_timeout());

      final result = await repository.searchMovies('batman');

      expect(result.getLeft().toNullable(), isA<TimeoutFailure>());
    });

    test('maps unexpected exceptions to UnknownFailure', () async {
      when(() => remote.searchMovies(any())).thenThrow(Exception('boom'));

      final result = await repository.searchMovies('batman');

      expect(result.getLeft().toNullable(), isA<UnknownFailure>());
    });
  });
}
