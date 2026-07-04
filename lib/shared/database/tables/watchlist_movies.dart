import 'package:drift/drift.dart';

/// Movies the user saved to their watchlist. Fully local — survives offline
/// and app restarts independently of the API cache.
// Explicit name — drift's default singularization yields 'WatchlistMovy'.
@DataClassName('WatchlistMovie')
class WatchlistMovies extends Table {
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get overview => text()();
  RealColumn get rating => real()();
  TextColumn get posterPath => text().nullable()();
  DateTimeColumn get releaseDate => dateTime().nullable()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
