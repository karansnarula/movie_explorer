import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_explorer/core/error/failure_messages.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';
import 'package:movie_explorer/core/network/network_info.dart';
import 'package:movie_explorer/core/router/routes.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/core/widgets/empty_state.dart';
import 'package:movie_explorer/core/widgets/error_retry.dart';
import 'package:movie_explorer/core/widgets/offline_banner.dart';
import 'package:movie_explorer/features/home/presentation/providers/movie_search_provider.dart';
import 'package:movie_explorer/features/home/presentation/providers/trending_movies_provider.dart';
import 'package:movie_explorer/features/home/presentation/widgets/movie_grid.dart';
import 'package:movie_explorer/features/home/presentation/widgets/shimmer_movie_grid.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

/// Home tab: trending grid; typing in the search field replaces the grid
/// with live results, clearing it brings trending back.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).update('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = ref.watch(searchQueryProvider);
    // Banner only knows "offline"; while connectivity is still resolving we
    // assume online rather than flash a banner on every cold start.
    final isOnline = ref.watch(isOnlineProvider).value ?? true;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabHome)),
      body: Column(
        children: [
          if (!isOnline) const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: ref.read(searchQueryProvider.notifier).update,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: query.trim().isEmpty
                ? const _TrendingSection()
                : const _SearchResultsSection(),
          ),
        ],
      ),
    );
  }
}

class _TrendingSection extends ConsumerWidget {
  const _TrendingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingMoviesProvider);
    return trending.when(
      loading: () => const ShimmerMovieGrid(),
      error: (error, _) => ErrorRetry(
        message: _messageFor(error, context.l10n),
        onRetry: () => ref.invalidate(trendingMoviesProvider),
      ),
      data: (movies) => RefreshIndicator(
        onRefresh: () => ref.refresh(trendingMoviesProvider.future),
        child: MovieGrid(
          movies: movies,
          onMovieTap: (movie) => _openDetail(context, movie),
        ),
      ),
    );
  }
}

class _SearchResultsSection extends ConsumerWidget {
  const _SearchResultsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);
    return results.when(
      // Keep previous results on screen while the next keystroke's search
      // is in flight — no shimmer flash between letters.
      skipLoadingOnReload: true,
      loading: () => const ShimmerMovieGrid(),
      error: (error, _) => ErrorRetry(
        message: _messageFor(error, context.l10n),
        onRetry: () => ref.invalidate(searchResultsProvider),
      ),
      data: (movies) => movies.isEmpty
          ? EmptyState(
              icon: Icons.search_off,
              title: context.l10n.searchNoResults(
                ref.watch(searchQueryProvider).trim(),
              ),
            )
          : MovieGrid(
              movies: movies,
              onMovieTap: (movie) => _openDetail(context, movie),
            ),
    );
  }
}

void _openDetail(BuildContext context, Movie movie) {
  unawaited(
    context.pushNamed(
      AppRoute.movieDetail.name,
      pathParameters: {'id': '${movie.id}'},
    ),
  );
}

String _messageFor(Object error, AppLocalizations l10n) =>
    error is Failure ? error.toMessage(l10n) : l10n.errorUnexpected;
