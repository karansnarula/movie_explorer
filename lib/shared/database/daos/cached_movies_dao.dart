import 'package:drift/drift.dart';
import 'package:movie_explorer/core/constants/movie_category.dart';
import 'package:movie_explorer/shared/database/app_database.dart';
import 'package:movie_explorer/shared/database/tables/cached_movies.dart';

part 'cached_movies_dao.g.dart';

@DriftAccessor(tables: [CachedMovies])
class CachedMoviesDao extends DatabaseAccessor<AppDatabase>
    with _$CachedMoviesDaoMixin {
  CachedMoviesDao(super.attachedDatabase);

  Future<List<CachedMovie>> getByCategory(MovieCategory category) => (select(
    cachedMovies,
  )..where((row) => row.category.equalsValue(category))).get();

  /// Atomically swaps the cached list for [category] with [rows] so readers
  /// never observe a half-refreshed category.
  Future<void> replaceCategory(
    MovieCategory category,
    List<CachedMoviesCompanion> rows,
  ) => transaction(() async {
    await (delete(
      cachedMovies,
    )..where((row) => row.category.equalsValue(category))).go();
    await batch((batch) => batch.insertAll(cachedMovies, rows));
  });

  Future<void> clear() => delete(cachedMovies).go();
}
