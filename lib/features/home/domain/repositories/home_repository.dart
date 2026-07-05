import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

abstract interface class HomeRepository {
  /// Trending movies of the week. Offline-first: serves fresh data when
  /// online (updating the cache), falls back to cache on network trouble.
  Future<Either<Failure, List<Movie>>> getTrendingMovies();

  /// Live search against TMDB. Not cached — results are as volatile as the
  /// query itself.
  Future<Either<Failure, List<Movie>>> searchMovies(String query);
}
