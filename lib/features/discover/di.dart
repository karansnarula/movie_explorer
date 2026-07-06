import 'package:movie_explorer/core/network/dio_provider.dart';
import 'package:movie_explorer/features/discover/data/datasources/discover_remote_data_source.dart';
import 'package:movie_explorer/features/discover/data/repositories/discover_repository_impl.dart';
import 'package:movie_explorer/features/discover/domain/repositories/discover_repository.dart';
import 'package:movie_explorer/features/discover/domain/usecases/get_latest_trailers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'di.g.dart';

@riverpod
DiscoverRemoteDataSource discoverRemoteDataSource(Ref ref) =>
    DiscoverRemoteDataSource(ref.watch(dioProvider));

@riverpod
DiscoverRepository discoverRepository(Ref ref) =>
    DiscoverRepositoryImpl(ref.watch(discoverRemoteDataSourceProvider));

@riverpod
GetLatestTrailers getLatestTrailers(Ref ref) =>
    GetLatestTrailers(ref.watch(discoverRepositoryProvider));
