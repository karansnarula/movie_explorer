import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/either_guard.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/discover/data/datasources/discover_remote_data_source.dart';
import 'package:movie_explorer/features/discover/domain/entities/movie_trailer.dart';
import 'package:movie_explorer/features/discover/domain/repositories/discover_repository.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto_mapper.dart';
import 'package:movie_explorer/shared/movies/data/video_dto.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  const DiscoverRepositoryImpl(this._remote);

  final DiscoverRemoteDataSource _remote;

  /// TMDB has no bulk-videos endpoint, so this is n+1 by API shape. Lookups
  /// are capped and run concurrently; one failed lookup only drops that
  /// movie from the feed.
  static const _maxLookups = 10;

  @override
  Future<Either<Failure, List<MovieTrailer>>> getLatestTrailers() =>
      guardRemote(() async {
        final nowPlaying = await _remote.getNowPlaying();
        final lookups = await Future.wait(
          nowPlaying.results.take(_maxLookups).map((movie) async {
            try {
              final videos = await _remote.getVideos(movie.id);
              final trailer = videos.toTrailers().firstOrNull;
              return trailer == null
                  ? null
                  : MovieTrailer(movie: movie.toEntity(), trailer: trailer);
            } on DioException {
              return null;
            }
          }),
        );
        return lookups.nonNulls.toList();
      });
}
