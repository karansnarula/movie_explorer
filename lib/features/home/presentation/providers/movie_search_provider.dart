import 'package:movie_explorer/features/home/di.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'movie_search_provider.g.dart';

/// Raw text of the home search field. Empty string = not searching.
@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  String build() => '';

  // A command method, not a setter: a `query` setter would need a getter
  // (avoid_setters_without_getters), and a getter on a notifier bypasses
  // provider reactivity (riverpod's avoid_public_notifier_properties).
  // ignore: use_setters_to_change_properties
  void update(String value) => state = value;
}

/// Debounce window between the last keystroke and the API call.
/// A provider (not a const) so tests override it to [Duration.zero].
@riverpod
Duration searchDebounceDuration(Ref ref) => const Duration(milliseconds: 400);

/// Search results for the current query, debounced.
///
/// Every keystroke rebuilds this provider. Each rebuild disposes the
/// previous build (running its `onDispose`), so a build that was superseded
/// during the debounce window aborts before ever hitting the network — only
/// the last keystroke's build survives to make the API call.
@riverpod
Future<List<Movie>> searchResults(Ref ref) async {
  final query = ref.watch(searchQueryProvider).trim();
  if (query.isEmpty) return const [];

  var superseded = false;
  ref.onDispose(() => superseded = true);
  await Future<void>.delayed(ref.watch(searchDebounceDurationProvider));
  if (superseded) throw const _DebounceAborted();

  final result = await ref.watch(searchMoviesProvider)(query);
  return result.fold((failure) => throw failure, (movies) => movies);
}

/// Thrown by builds cancelled mid-debounce; Riverpod discards superseded
/// build results entirely, so this never reaches the UI.
final class _DebounceAborted implements Exception {
  const _DebounceAborted();
}
