import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/detail/domain/entities/cast_member.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/domain/trailer.dart';

abstract interface class DetailRepository {
  Future<Either<Failure, MovieDetail>> getMovieDetail(int movieId);
  Future<Either<Failure, List<CastMember>>> getCredits(int movieId);
  Future<Either<Failure, List<Trailer>>> getTrailers(int movieId);
  Future<Either<Failure, List<Movie>>> getSimilar(int movieId);
}
