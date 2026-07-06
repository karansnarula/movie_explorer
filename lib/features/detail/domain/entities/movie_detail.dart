import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

part 'movie_detail.freezed.dart';

@freezed
abstract class MovieDetail with _$MovieDetail {
  const factory MovieDetail({
    required int id,
    required String title,
    required String overview,
    required double rating,
    required String? posterPath,
    required String? backdropPath,
    required DateTime? releaseDate,
    required int? runtimeMinutes,
    required List<String> genres,
    required String tagline,
  }) = _MovieDetail;

  const MovieDetail._();

  /// Summary form used when persisting to the watchlist.
  Movie toSummary() => Movie(
    id: id,
    title: title,
    overview: overview,
    rating: rating,
    posterPath: posterPath,
    releaseDate: releaseDate,
  );
}
