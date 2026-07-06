import 'package:fpdart/fpdart.dart';
import 'package:movie_explorer/core/error/either_guard.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/watchlist/data/mappers/watchlist_row_mapper.dart';
import 'package:movie_explorer/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:movie_explorer/shared/database/daos/watchlist_dao.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

/// The drift DAO already is the local data source, so no extra facade here.
class WatchlistRepositoryImpl implements WatchlistRepository {
  // Injectable clock: drift stores DateTime at second precision, so tests
  // need distinct timestamps to assert ordering.
  WatchlistRepositoryImpl(this._dao, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final WatchlistDao _dao;
  final DateTime Function() _now;

  @override
  Stream<List<Movie>> watchAll() => _dao.watchAll().map(
    (rows) => rows.map((row) => row.toEntity()).toList(),
  );

  @override
  Stream<bool> watchContains(int movieId) => _dao.watchContains(movieId);

  @override
  Future<Either<Failure, Unit>> add(Movie movie) => guardCache(() async {
    await _dao.add(movie.toWatchlistCompanion(addedAt: _now()));
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> remove(int movieId) => guardCache(() async {
    await _dao.remove(movieId);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> clear() => guardCache(() async {
    await _dao.clear();
    return unit;
  });
}
