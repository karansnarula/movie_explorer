import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/constants/movie_category.dart';
import 'package:movie_explorer/core/error/dio_error_mapper.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/network/network_info.dart';
import 'package:movie_explorer/features/home/data/datasources/home_local_data_source.dart';
import 'package:movie_explorer/features/home/data/datasources/home_remote_data_source.dart';
import 'package:movie_explorer/features/home/data/mappers/movie_cache_mapper.dart';
import 'package:movie_explorer/features/home/domain/repositories/home_repository.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto_mapper.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl({
    required this._remote,
    required this._local,
    required this._networkInfo,
  });

  final HomeRemoteDataSource _remote;
  final HomeLocalDataSource _local;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<Movie>>> getTrendingMovies() async {
    if (await _networkInfo.isConnected) {
      try {
        final page = await _remote.getTrendingMovies();
        await _cacheSilently(page.results);
        return right(page.results.toEntities());
      } on DioException catch (exception) {
        // Transport said "connected" but the call still failed (flaky wifi,
        // TMDB hiccup) — stale data beats an error screen.
        final cached = await _readCache();
        if (cached.isNotEmpty) return right(cached);
        return left(mapDioError(exception));
      } on Exception {
        return left(const UnknownFailure());
      }
    }

    final cached = await _readCache();
    return cached.isNotEmpty ? right(cached) : left(const NetworkFailure());
  }

  @override
  Future<Either<Failure, List<Movie>>> searchMovies(String query) async {
    try {
      final page = await _remote.searchMovies(query);
      return right(page.results.toEntities());
    } on DioException catch (exception) {
      return left(mapDioError(exception));
    } on Exception {
      return left(const UnknownFailure());
    }
  }

  Future<List<Movie>> _readCache() async {
    try {
      final rows = await _local.getCachedMovies(MovieCategory.trending);
      return rows.map((row) => row.toEntity()).toList();
    } on Exception {
      // A broken cache should surface as "no cache", not mask the real error.
      return const [];
    }
  }

  /// A failed cache write must never fail a successful fetch.
  Future<void> _cacheSilently(List<MovieDto> movies) async {
    try {
      await _local.cacheMovies(MovieCategory.trending, movies);
    } on Exception catch (exception) {
      debugPrint('Trending cache write failed: $exception');
    }
  }
}
