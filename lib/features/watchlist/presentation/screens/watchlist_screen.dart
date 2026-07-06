import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_explorer/core/constants/image_sizes.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';
import 'package:movie_explorer/core/router/routes.dart';
import 'package:movie_explorer/core/theme/app_colors.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/core/widgets/empty_state.dart';
import 'package:movie_explorer/core/widgets/error_retry.dart';
import 'package:movie_explorer/features/watchlist/di.dart';
import 'package:movie_explorer/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final watchlistAsync = ref.watch(watchlistProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabWatchlist)),
      body: watchlistAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorRetry(
          message: l10n.errorCache,
          onRetry: () => ref.invalidate(watchlistProvider),
        ),
        data: (movies) => movies.isEmpty
            ? EmptyState(
                icon: Icons.bookmark_outline,
                title: l10n.watchlistEmptyTitle,
                subtitle: l10n.watchlistEmptySubtitle,
              )
            : ListView.builder(
                itemCount: movies.length,
                itemBuilder: (context, index) =>
                    _WatchlistTile(movie: movies[index]),
              ),
      ),
    );
  }
}

class _WatchlistTile extends ConsumerWidget {
  const _WatchlistTile({required this.movie});

  final Movie movie;

  void _remove(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final add = ref.read(addToWatchlistProvider);
    unawaited(ref.read(removeFromWatchlistProvider)(movie.id));
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.removedFromWatchlist),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => unawaited(add(movie)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey(movie.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _remove(context, ref),
      background: ColoredBox(
        color: theme.colorScheme.errorContainer,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xl),
            child: Icon(
              Icons.delete_outline,
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
        ),
      ),
      child: ListTile(
        leading: _PosterThumb(posterPath: movie.posterPath),
        title: Text(movie.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Row(
          children: [
            Icon(
              Icons.star_rounded,
              size: 14,
              color: context.appColors.ratingStar,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(movie.rating.toStringAsFixed(1)),
            if (movie.releaseDate case final date?) ...[
              const SizedBox(width: AppSpacing.md),
              Text('${date.year}'),
            ],
          ],
        ),
        onTap: () => context.pushMovieDetail(movie.id),
      ),
    );
  }
}

class _PosterThumb extends StatelessWidget {
  const _PosterThumb({required this.posterPath});

  final String? posterPath;

  @override
  Widget build(BuildContext context) {
    final url = tmdbImageUrl(posterPath, TmdbImageSize.poster);
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox(
        width: 48,
        height: 72,
        child: url == null
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(Icons.movie_outlined, color: scheme.outline),
              )
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                errorWidget: (context, _, _) =>
                    ColoredBox(color: scheme.surfaceContainerHighest),
              ),
      ),
    );
  }
}
