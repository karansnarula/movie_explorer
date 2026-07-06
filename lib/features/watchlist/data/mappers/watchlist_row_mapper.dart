import 'package:drift/drift.dart';
import 'package:movie_explorer/shared/database/app_database.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

extension WatchlistRowMapper on WatchlistMovie {
  Movie toEntity() => Movie(
    id: id,
    title: title,
    overview: overview,
    rating: rating,
    posterPath: posterPath,
    releaseDate: releaseDate,
  );
}

extension MovieToWatchlistRow on Movie {
  WatchlistMoviesCompanion toWatchlistCompanion({required DateTime addedAt}) =>
      WatchlistMoviesCompanion.insert(
        // Single-column int PK aliases the rowid, so drift makes it optional.
        id: Value(id),
        title: title,
        overview: overview,
        rating: rating,
        posterPath: Value(posterPath),
        releaseDate: Value(releaseDate),
        addedAt: addedAt,
      );
}
