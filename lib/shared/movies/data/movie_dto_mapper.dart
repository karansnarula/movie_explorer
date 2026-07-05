import 'package:movie_explorer/shared/movies/data/movie_dto.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

extension MovieDtoMapper on MovieDto {
  Movie toEntity() => Movie(
    id: id,
    title: title,
    overview: overview,
    rating: voteAverage,
    posterPath: posterPath,
    // TMDB sends '' (not null) for unknown dates; tryParse handles both.
    releaseDate: DateTime.tryParse(releaseDate ?? ''),
  );
}

extension MovieDtoListMapper on List<MovieDto> {
  List<Movie> toEntities() => map((dto) => dto.toEntity()).toList();
}
