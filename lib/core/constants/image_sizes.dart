import 'package:movie_explorer/core/config/env.dart';

/// TMDB image size buckets (https://developer.themoviedb.org/docs/image-basics).
///
/// Requesting the right bucket instead of `original` keeps downloads small and
/// lets `cached_network_image` reuse identical URLs across screens.
enum TmdbImageSize {
  poster('w500'),
  backdrop('w780'),
  profile('w185');

  const TmdbImageSize(this.bucket);

  /// Path segment TMDB expects, e.g. `w500`.
  final String bucket;
}

/// Builds a full TMDB image URL from an API-relative image path.
///
/// TMDB returns paths with a leading slash (`/abc123.jpg`) or `null` when the
/// artwork is missing; `null` in → `null` out so callers can branch to a
/// placeholder.
String? tmdbImageUrl(String? path, TmdbImageSize size) =>
    path == null ? null : '${Env.tmdbImageBaseUrl}/${size.bucket}$path';
