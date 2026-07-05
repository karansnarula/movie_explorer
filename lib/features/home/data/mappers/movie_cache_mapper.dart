import 'package:drift/drift.dart';
import 'package:movie_explorer/core/constants/movie_category.dart';
import 'package:movie_explorer/shared/database/app_database.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

/// DTO → Drift row, tagged with the list it belongs to.
extension MovieDtoToCache on MovieDto {
  CachedMoviesCompanion toCacheCompanion(
    MovieCategory category, {
    required DateTime cachedAt,
  }) => CachedMoviesCompanion.insert(
    id: id,
    title: title,
    overview: overview,
    rating: voteAverage,
    posterPath: Value(posterPath),
    releaseDate: Value(DateTime.tryParse(releaseDate ?? '')),
    category: category,
    cachedAt: cachedAt,
  );
}

/// Drift row → domain entity, for serving lists from cache.
extension CachedMovieToEntity on CachedMovie {
  Movie toEntity() => Movie(
    id: id,
    title: title,
    overview: overview,
    rating: rating,
    posterPath: posterPath,
    releaseDate: releaseDate,
  );
}
