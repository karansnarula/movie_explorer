import 'package:freezed_annotation/freezed_annotation.dart';

part 'movie.freezed.dart';

/// Movie summary as it appears in lists (trending, search, similar, …).
///
/// Lives in `shared/` rather than one feature because home, detail, discover
/// and watchlist all trade in this type — a small shared kernel beats
/// cross-feature imports or four duplicated models.
@freezed
abstract class Movie with _$Movie {
  const factory Movie({
    required int id,
    required String title,
    required String overview,

    /// TMDB vote average on a 0–10 scale.
    required double rating,

    /// API-relative poster path (`/abc.jpg`); null when TMDB has no artwork.
    required String? posterPath,
    required DateTime? releaseDate,
  }) = _Movie;
}
