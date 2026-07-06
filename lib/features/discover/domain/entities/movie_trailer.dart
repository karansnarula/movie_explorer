import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/domain/trailer.dart';

part 'movie_trailer.freezed.dart';

/// A now-playing movie paired with its primary YouTube trailer.
@freezed
abstract class MovieTrailer with _$MovieTrailer {
  const factory MovieTrailer({
    required Movie movie,
    required Trailer trailer,
  }) = _MovieTrailer;
}
