import 'package:movie_explorer/shared/database/app_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

/// App-wide singleton database. `keepAlive` because SQLite connections are
/// expensive and the cache/watchlist are used across every tab.
///
/// Lives in its own file (not `app_database.dart`) because drift_dev and
/// riverpod_generator would otherwise both target the same `.g.dart` part.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}
