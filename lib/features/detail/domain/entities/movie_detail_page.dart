import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:movie_explorer/features/detail/domain/entities/cast_member.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/domain/trailer.dart';

part 'movie_detail_page.freezed.dart';

/// Everything the detail screen renders in one aggregate.
@freezed
abstract class MovieDetailPage with _$MovieDetailPage {
  const factory MovieDetailPage({
    required MovieDetail detail,
    required List<CastMember> cast,
    required List<Trailer> trailers,
    required List<Movie> similar,
  }) = _MovieDetailPage;
}
