import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/either_guard.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/detail/data/datasources/detail_remote_data_source.dart';
import 'package:movie_explorer/features/detail/data/models/credits_response_dto.dart';
import 'package:movie_explorer/features/detail/data/models/movie_detail_dto.dart';
import 'package:movie_explorer/features/detail/domain/entities/cast_member.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail.dart';
import 'package:movie_explorer/features/detail/domain/repositories/detail_repository.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto_mapper.dart';
import 'package:movie_explorer/shared/movies/data/video_dto.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/domain/trailer.dart';

/// Remote-only: detail pages are cheap to refetch and change rarely, so they
/// don't participate in the Drift cache.
class DetailRepositoryImpl implements DetailRepository {
  const DetailRepositoryImpl(this._remote);

  final DetailRemoteDataSource _remote;

  @override
  Future<Either<Failure, MovieDetail>> getMovieDetail(int movieId) =>
      guardRemote(
        () async => (await _remote.getMovieDetail(movieId)).toEntity(),
      );

  @override
  Future<Either<Failure, List<CastMember>>> getCredits(int movieId) =>
      guardRemote(() async => (await _remote.getCredits(movieId)).toEntities());

  @override
  Future<Either<Failure, List<Trailer>>> getTrailers(int movieId) =>
      guardRemote(() async => (await _remote.getVideos(movieId)).toTrailers());

  @override
  Future<Either<Failure, List<Movie>>> getSimilar(int movieId) => guardRemote(
    () async => (await _remote.getSimilar(movieId)).results.toEntities(),
  );
}
