import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/home/domain/repositories/home_repository.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

class SearchMovies {
  const SearchMovies(this._repository);

  final HomeRepository _repository;

  /// Blank queries short-circuit to an empty result without touching the
  /// network — "no query" is a valid state, not an error.
  Future<Either<Failure, List<Movie>>> call(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return Future.value(right(const <Movie>[]));
    }
    return _repository.searchMovies(trimmed);
  }
}
