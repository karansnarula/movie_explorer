import 'package:movie_explorer/core/constants/movie_category.dart';
import 'package:movie_explorer/features/detail/domain/entities/cast_member.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail_page.dart';
import 'package:movie_explorer/shared/database/app_database.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto.dart';
import 'package:movie_explorer/shared/movies/data/movie_page_dto.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/domain/trailer.dart';

Movie buildMovie({
  int id = 1,
  String title = 'Inception',
  double rating = 8.4,
  String? posterPath = '/poster.jpg',
  DateTime? releaseDate,
}) => Movie(
  id: id,
  title: title,
  overview: 'A thief who steals corporate secrets…',
  rating: rating,
  posterPath: posterPath,
  releaseDate: releaseDate ?? DateTime(2010, 7, 16),
);

MovieDto buildMovieDto({
  int id = 1,
  String title = 'Inception',
  double voteAverage = 8.4,
  String? posterPath = '/poster.jpg',
  String? releaseDate = '2010-07-16',
}) => MovieDto(
  id: id,
  title: title,
  overview: 'A thief who steals corporate secrets…',
  voteAverage: voteAverage,
  posterPath: posterPath,
  releaseDate: releaseDate,
);

MoviePageDto buildMoviePage({List<MovieDto>? results}) =>
    MoviePageDto(results: results ?? [buildMovieDto()], totalResults: 1);

MovieDetail buildMovieDetail({
  int id = 1,
  String title = 'Inception',
  String? posterPath,
  String? backdropPath,
}) => MovieDetail(
  id: id,
  title: title,
  overview: 'A thief who steals corporate secrets…',
  rating: 8.4,
  posterPath: posterPath,
  backdropPath: backdropPath,
  releaseDate: DateTime(2010, 7, 16),
  runtimeMinutes: 148,
  genres: const ['Action', 'Sci-Fi'],
  tagline: 'Your mind is the scene of the crime.',
);

CastMember buildCastMember({int id = 10, String name = 'Leo DiCaprio'}) =>
    CastMember(id: id, name: name, character: 'Cobb', profilePath: null);

Trailer buildTrailer({String key = 'abc123'}) =>
    Trailer(key: key, name: 'Official Trailer');

MovieDetailPage buildMovieDetailPage({
  MovieDetail? detail,
  List<CastMember>? cast,
  List<Trailer>? trailers,
  List<Movie>? similar,
}) => MovieDetailPage(
  detail: detail ?? buildMovieDetail(),
  cast: cast ?? [buildCastMember()],
  trailers: trailers ?? const [],
  similar: similar ?? [buildMovie(posterPath: null)],
);

CachedMovie buildCachedMovie({
  int id = 1,
  String title = 'Inception',
  MovieCategory category = MovieCategory.trending,
}) => CachedMovie(
  id: id,
  title: title,
  overview: 'A thief who steals corporate secrets…',
  rating: 8.4,
  posterPath: '/poster.jpg',
  releaseDate: DateTime(2010, 7, 16),
  category: category,
  cachedAt: DateTime(2026, 7, 6),
);
