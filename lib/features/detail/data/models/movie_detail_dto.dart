import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail.dart';

part 'movie_detail_dto.freezed.dart';
part 'movie_detail_dto.g.dart';

@freezed
abstract class GenreDto with _$GenreDto {
  const factory GenreDto({required int id, @Default('') String name}) =
      _GenreDto;

  factory GenreDto.fromJson(Map<String, dynamic> json) =>
      _$GenreDtoFromJson(json);
}

@freezed
abstract class MovieDetailDto with _$MovieDetailDto {
  const factory MovieDetailDto({
    required int id,
    required String title,
    @Default('') String overview,
    @JsonKey(name: 'vote_average') @Default(0) double voteAverage,
    @JsonKey(name: 'poster_path') String? posterPath,
    @JsonKey(name: 'backdrop_path') String? backdropPath,
    @JsonKey(name: 'release_date') String? releaseDate,
    int? runtime,
    @Default([]) List<GenreDto> genres,
    String? tagline,
  }) = _MovieDetailDto;

  factory MovieDetailDto.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailDtoFromJson(json);
}

extension MovieDetailDtoMapper on MovieDetailDto {
  MovieDetail toEntity() => MovieDetail(
    id: id,
    title: title,
    overview: overview,
    rating: voteAverage,
    posterPath: posterPath,
    backdropPath: backdropPath,
    releaseDate: DateTime.tryParse(releaseDate ?? ''),
    // TMDB reports 0 for unknown runtimes.
    runtimeMinutes: (runtime ?? 0) > 0 ? runtime : null,
    genres: genres.map((genre) => genre.name).toList(),
    tagline: tagline ?? '',
  );
}
