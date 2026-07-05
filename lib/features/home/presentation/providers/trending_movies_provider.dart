import 'package:movie_explorer/features/home/di.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'trending_movies_provider.g.dart';

/// Trending list state. Bridges the domain's `Either` into `AsyncValue`:
/// failures are thrown so widgets get a typed `Failure` via `AsyncError`
/// and render it with `failure.toMessage(l10n)`.
@riverpod
class TrendingMovies extends _$TrendingMovies {
  @override
  Future<List<Movie>> build() async {
    final result = await ref.watch(getTrendingMoviesProvider)();
    return result.fold((failure) => throw failure, (movies) => movies);
  }
}
