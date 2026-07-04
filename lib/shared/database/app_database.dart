import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:movie_explorer/core/constants/movie_category.dart';
import 'package:movie_explorer/shared/database/daos/cached_movies_dao.dart';
import 'package:movie_explorer/shared/database/daos/watchlist_dao.dart';
import 'package:movie_explorer/shared/database/tables/cached_movies.dart';
import 'package:movie_explorer/shared/database/tables/watchlist_movies.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [CachedMovies, WatchlistMovies],
  daos: [CachedMoviesDao, WatchlistDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'movie_explorer'));

  /// Tests inject an in-memory executor (`NativeDatabase.memory()`).
  /// `e` matches the generated super constructor's parameter name.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;
}
