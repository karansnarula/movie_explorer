import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

abstract interface class WatchlistRepository {
  /// Reactive reads return bare streams — a deliberate exception to the
  /// `Either` rule: the watchlist is local-only, and wrapping every emission
  /// in Either would push failure handling into every UI rebuild for errors
  /// that can realistically only be programming bugs.
  Stream<List<Movie>> watchAll();

  Stream<bool> watchContains(int movieId);

  Future<Either<Failure, Unit>> add(Movie movie);

  Future<Either<Failure, Unit>> remove(int movieId);

  Future<Either<Failure, Unit>> clear();
}
