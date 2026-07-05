import 'package:dio/dio.dart';
import 'package:movie_explorer/shared/movies/data/movie_page_dto.dart';
import 'package:retrofit/retrofit.dart';

part 'home_remote_data_source.g.dart';

/// Typed TMDB endpoints used by the home feature. Auth is injected by the
/// shared Dio's interceptor — no credentials here.
@RestApi()
abstract class HomeRemoteDataSource {
  factory HomeRemoteDataSource(Dio dio) = _HomeRemoteDataSource;

  @GET('/trending/movie/week')
  Future<MoviePageDto> getTrendingMovies();

  @GET('/search/movie')
  Future<MoviePageDto> searchMovies(@Query('query') String query);
}
