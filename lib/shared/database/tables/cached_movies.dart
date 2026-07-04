import 'package:drift/drift.dart';
import 'package:movie_explorer/core/constants/movie_category.dart';

/// Offline cache for category lists (trending / now playing / top rated).
///
/// A movie can appear in several categories, hence the composite primary key.
/// Rows are replaced wholesale per category on refresh; `cachedAt` lets the
/// UI say how stale the data is when offline.
// Explicit name — drift's default singularization yields 'CachedMovy'.
@DataClassName('CachedMovie')
class CachedMovies extends Table {
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get overview => text()();
  RealColumn get rating => real()();
  TextColumn get posterPath => text().nullable()();
  DateTimeColumn get releaseDate => dateTime().nullable()();
  TextColumn get category => textEnum<MovieCategory>()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id, category};
}
