import 'package:movie_explorer/features/watchlist/di.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'watchlist_providers.g.dart';

@riverpod
Stream<List<Movie>> watchlist(Ref ref) => ref.watch(watchWatchlistProvider)();

@riverpod
Stream<bool> isInWatchlist(Ref ref, int movieId) =>
    ref.watch(watchIsInWatchlistProvider)(movieId);
