import 'package:movie_explorer/core/constants/movie_category.dart';
import 'package:movie_explorer/features/home/data/mappers/movie_cache_mapper.dart';
import 'package:movie_explorer/shared/database/app_database.dart';
import 'package:movie_explorer/shared/database/daos/cached_movies_dao.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto.dart';

/// Thin facade over [CachedMoviesDao] so the repository speaks in DTOs and
/// categories instead of Drift companions.
class HomeLocalDataSource {
  const HomeLocalDataSource(this._dao);

  final CachedMoviesDao _dao;

  Future<List<CachedMovie>> getCachedMovies(MovieCategory category) =>
      _dao.getByCategory(category);

  Future<void> cacheMovies(MovieCategory category, List<MovieDto> movies) {
    final cachedAt = DateTime.now();
    return _dao.replaceCategory(
      category,
      movies
          .map((dto) => dto.toCacheCompanion(category, cachedAt: cachedAt))
          .toList(),
    );
  }
}
