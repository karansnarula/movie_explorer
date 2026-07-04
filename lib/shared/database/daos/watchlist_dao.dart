import 'package:drift/drift.dart';
import 'package:movie_explorer/shared/database/app_database.dart';
import 'package:movie_explorer/shared/database/tables/watchlist_movies.dart';

part 'watchlist_dao.g.dart';

@DriftAccessor(tables: [WatchlistMovies])
class WatchlistDao extends DatabaseAccessor<AppDatabase>
    with _$WatchlistDaoMixin {
  WatchlistDao(super.attachedDatabase);

  /// Newest additions first. A stream so the watchlist screen and the detail
  /// FAB update reactively on every change.
  Stream<List<WatchlistMovie>> watchAll() => (select(
    watchlistMovies,
  )..orderBy([(row) => OrderingTerm.desc(row.addedAt)])).watch();

  Stream<bool> watchContains(int id) => (select(
    watchlistMovies,
  )..where((row) => row.id.equals(id))).watch().map((rows) => rows.isNotEmpty);

  Future<void> add(WatchlistMoviesCompanion entry) =>
      into(watchlistMovies).insertOnConflictUpdate(entry);

  Future<int> remove(int id) =>
      (delete(watchlistMovies)..where((row) => row.id.equals(id))).go();

  Future<void> clear() => delete(watchlistMovies).go();
}
