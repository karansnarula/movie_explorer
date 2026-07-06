import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

class WatchWatchlist {
  const WatchWatchlist(this._repository);
  final WatchlistRepository _repository;

  Stream<List<Movie>> call() => _repository.watchAll();
}

class WatchIsInWatchlist {
  const WatchIsInWatchlist(this._repository);
  final WatchlistRepository _repository;

  Stream<bool> call(int movieId) => _repository.watchContains(movieId);
}

class AddToWatchlist {
  const AddToWatchlist(this._repository);
  final WatchlistRepository _repository;

  Future<Either<Failure, Unit>> call(Movie movie) => _repository.add(movie);
}

class RemoveFromWatchlist {
  const RemoveFromWatchlist(this._repository);
  final WatchlistRepository _repository;

  Future<Either<Failure, Unit>> call(int movieId) =>
      _repository.remove(movieId);
}

class ClearWatchlist {
  const ClearWatchlist(this._repository);
  final WatchlistRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.clear();
}
