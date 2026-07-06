import 'package:dio/dio.dart';
import 'package:movie_explorer/features/detail/data/models/credits_response_dto.dart';
import 'package:movie_explorer/features/detail/data/models/movie_detail_dto.dart';
import 'package:movie_explorer/shared/movies/data/movie_page_dto.dart';
import 'package:movie_explorer/shared/movies/data/video_dto.dart';
import 'package:retrofit/retrofit.dart';

part 'detail_remote_data_source.g.dart';

@RestApi()
abstract class DetailRemoteDataSource {
  factory DetailRemoteDataSource(Dio dio) = _DetailRemoteDataSource;

  @GET('/movie/{id}')
  Future<MovieDetailDto> getMovieDetail(@Path('id') int movieId);

  @GET('/movie/{id}/credits')
  Future<CreditsResponseDto> getCredits(@Path('id') int movieId);

  @GET('/movie/{id}/videos')
  Future<VideosResponseDto> getVideos(@Path('id') int movieId);

  @GET('/movie/{id}/similar')
  Future<MoviePageDto> getSimilar(@Path('id') int movieId);
}
