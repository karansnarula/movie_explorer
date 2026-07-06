import 'package:dio/dio.dart';
import 'package:movie_explorer/shared/movies/data/movie_page_dto.dart';
import 'package:movie_explorer/shared/movies/data/video_dto.dart';
import 'package:retrofit/retrofit.dart';

part 'discover_remote_data_source.g.dart';

@RestApi()
abstract class DiscoverRemoteDataSource {
  factory DiscoverRemoteDataSource(Dio dio) = _DiscoverRemoteDataSource;

  @GET('/movie/now_playing')
  Future<MoviePageDto> getNowPlaying();

  @GET('/movie/{id}/videos')
  Future<VideosResponseDto> getVideos(@Path('id') int movieId);
}
