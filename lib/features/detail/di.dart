import 'package:movie_explorer/core/network/dio_provider.dart';
import 'package:movie_explorer/features/detail/data/datasources/detail_remote_data_source.dart';
import 'package:movie_explorer/features/detail/data/repositories/detail_repository_impl.dart';
import 'package:movie_explorer/features/detail/domain/repositories/detail_repository.dart';
import 'package:movie_explorer/features/detail/domain/usecases/get_movie_detail_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'di.g.dart';

@riverpod
DetailRemoteDataSource detailRemoteDataSource(Ref ref) =>
    DetailRemoteDataSource(ref.watch(dioProvider));

@riverpod
DetailRepository detailRepository(Ref ref) =>
    DetailRepositoryImpl(ref.watch(detailRemoteDataSourceProvider));

@riverpod
GetMovieDetailPage getMovieDetailPage(Ref ref) =>
    GetMovieDetailPage(ref.watch(detailRepositoryProvider));
