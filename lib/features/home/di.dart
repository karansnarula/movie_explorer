import 'package:movie_explorer/core/network/dio_provider.dart';
import 'package:movie_explorer/core/network/network_info.dart';
import 'package:movie_explorer/features/home/data/datasources/home_local_data_source.dart';
import 'package:movie_explorer/features/home/data/datasources/home_remote_data_source.dart';
import 'package:movie_explorer/features/home/data/repositories/home_repository_impl.dart';
import 'package:movie_explorer/features/home/domain/repositories/home_repository.dart';
import 'package:movie_explorer/features/home/domain/usecases/get_trending_movies.dart';
import 'package:movie_explorer/features/home/domain/usecases/search_movies.dart';
import 'package:movie_explorer/shared/database/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'di.g.dart';

/// Composition root for the home feature — the one place allowed to see both
/// the domain interfaces and their data-layer implementations. Everything in
/// presentation depends on the use case providers below, never on `data/`.

@riverpod
HomeRemoteDataSource homeRemoteDataSource(Ref ref) =>
    HomeRemoteDataSource(ref.watch(dioProvider));

@riverpod
HomeLocalDataSource homeLocalDataSource(Ref ref) =>
    HomeLocalDataSource(ref.watch(appDatabaseProvider).cachedMoviesDao);

@riverpod
HomeRepository homeRepository(Ref ref) => HomeRepositoryImpl(
  remote: ref.watch(homeRemoteDataSourceProvider),
  local: ref.watch(homeLocalDataSourceProvider),
  networkInfo: ref.watch(networkInfoProvider),
);

@riverpod
GetTrendingMovies getTrendingMovies(Ref ref) =>
    GetTrendingMovies(ref.watch(homeRepositoryProvider));

@riverpod
SearchMovies searchMovies(Ref ref) =>
    SearchMovies(ref.watch(homeRepositoryProvider));
