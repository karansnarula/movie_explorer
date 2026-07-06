import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_explorer/core/constants/image_sizes.dart';
import 'package:movie_explorer/core/error/failure_messages.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';
import 'package:movie_explorer/core/router/routes.dart';
import 'package:movie_explorer/core/services/external_link_opener.dart';
import 'package:movie_explorer/core/theme/app_colors.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/core/widgets/error_retry.dart';
import 'package:movie_explorer/core/widgets/shimmer_box.dart';
import 'package:movie_explorer/features/detail/domain/entities/cast_member.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail.dart';
import 'package:movie_explorer/features/detail/domain/entities/movie_detail_page.dart';
import 'package:movie_explorer/features/detail/presentation/providers/movie_detail_page_provider.dart';
import 'package:movie_explorer/features/watchlist/di.dart';
import 'package:movie_explorer/features/watchlist/presentation/providers/watchlist_providers.dart';
import 'package:movie_explorer/shared/movies/domain/movie.dart';
import 'package:movie_explorer/shared/movies/domain/trailer.dart';
import 'package:movie_explorer/shared/movies/presentation/widgets/movie_card.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({required this.movieId, super.key});

  final int movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageAsync = ref.watch(movieDetailPageProvider(movieId));
    return pageAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const _DetailShimmer(),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorRetry(
          message: error is Failure
              ? error.toMessage(context.l10n)
              : context.l10n.errorUnexpected,
          onRetry: () => ref.invalidate(movieDetailPageProvider(movieId)),
        ),
      ),
      data: (page) => _DetailContent(page: page),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.page});

  final MovieDetailPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final detail = page.detail;
    return Scaffold(
      floatingActionButton: _WatchlistFab(detail: detail),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            flexibleSpace: FlexibleSpaceBar(
              background: _Backdrop(backdropPath: detail.backdropPath),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _Header(detail: detail),
            ),
          ),
          if (detail.overview.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Text(
                  detail.overview,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          if (page.cast.isNotEmpty) ...[
            _SectionTitle(title: l10n.castSection),
            SliverToBoxAdapter(child: _CastRail(cast: page.cast)),
          ],
          if (page.trailers.isNotEmpty) ...[
            _SectionTitle(title: l10n.trailersSection),
            SliverList.list(
              children: [
                for (final trailer in page.trailers.take(3))
                  _TrailerTile(trailer: trailer),
              ],
            ),
          ],
          if (page.similar.isNotEmpty) ...[
            _SectionTitle(title: l10n.similarSection),
            SliverToBoxAdapter(child: _SimilarRail(movies: page.similar)),
          ],
          const SliverPadding(
            padding: EdgeInsets.only(bottom: AppSpacing.xxl),
          ),
        ],
      ),
    );
  }
}

class _WatchlistFab extends ConsumerWidget {
  const _WatchlistFab({required this.detail});

  final MovieDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved = ref.watch(isInWatchlistProvider(detail.id)).value ?? false;
    return FloatingActionButton(
      tooltip: saved ? l10n.removeFromWatchlist : l10n.addToWatchlist,
      onPressed: () => unawaited(
        saved
            ? ref.read(removeFromWatchlistProvider)(detail.id)
            : ref.read(addToWatchlistProvider)(detail.toSummary()),
      ),
      child: Icon(saved ? Icons.bookmark : Icons.bookmark_add_outlined),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.backdropPath});

  final String? backdropPath;

  @override
  Widget build(BuildContext context) {
    final url = tmdbImageUrl(backdropPath, TmdbImageSize.backdrop);
    final scheme = Theme.of(context).colorScheme;
    if (url == null) {
      return ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Icon(Icons.movie_outlined, size: 64, color: scheme.outline),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, _) =>
          const ShimmerBox(borderRadius: BorderRadius.zero),
      errorWidget: (context, _, _) =>
          ColoredBox(color: scheme.surfaceContainerHighest),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.detail});

  final MovieDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final metaStyle = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: AspectRatio(
                aspectRatio: AppAspectRatio.poster,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: _Poster(posterPath: detail.posterPath),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(detail.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: context.appColors.ratingStar,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            detail.rating.toStringAsFixed(1),
                            style: metaStyle,
                          ),
                        ],
                      ),
                      if (detail.releaseDate case final date?)
                        Text('${date.year}', style: metaStyle),
                      if (detail.runtimeMinutes case final minutes?)
                        Text(l10n.runtimeMinutes(minutes), style: metaStyle),
                    ],
                  ),
                  if (detail.tagline.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      detail.tagline,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (detail.genres.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final genre in detail.genres)
                Chip(
                  label: Text(genre),
                  labelStyle: theme.textTheme.labelSmall,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.posterPath});

  final String? posterPath;

  @override
  Widget build(BuildContext context) {
    final url = tmdbImageUrl(posterPath, TmdbImageSize.poster);
    final scheme = Theme.of(context).colorScheme;
    if (url == null) {
      return ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Icon(Icons.movie_outlined, color: scheme.outline),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, _) =>
          const ShimmerBox(borderRadius: BorderRadius.zero),
      errorWidget: (context, _, _) =>
          ColoredBox(color: scheme.surfaceContainerHighest),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _CastRail extends StatelessWidget {
  const _CastRail({required this.cast});

  final List<CastMember> cast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: cast.length,
        separatorBuilder: (context, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final member = cast[index];
          final url = tmdbImageUrl(member.profilePath, TmdbImageSize.profile);
          return SizedBox(
            width: 80,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  foregroundImage: url == null
                      ? null
                      : CachedNetworkImageProvider(url),
                  child: const Icon(Icons.person_outline),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  member.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall,
                ),
                Text(
                  member.character,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TrailerTile extends ConsumerWidget {
  const _TrailerTile({required this.trailer});

  final Trailer trailer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: SizedBox(
          width: 100,
          child: AspectRatio(
            aspectRatio: AppAspectRatio.backdrop,
            child: CachedNetworkImage(
              imageUrl: trailer.thumbnailUrl,
              fit: BoxFit.cover,
              errorWidget: (context, _, _) => ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        ),
      ),
      title: Text(trailer.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.play_circle_outline),
      onTap: () => unawaited(
        ref.read(externalLinkOpenerProvider).open(trailer.watchUrl),
      ),
    );
  }
}

class _SimilarRail extends StatelessWidget {
  const _SimilarRail({required this.movies});

  final List<Movie> movies;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 236,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: movies.length,
        separatorBuilder: (context, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final movie = movies[index];
          return SizedBox(
            width: 130,
            child: MovieCard(
              movie: movie,
              onTap: () => context.pushMovieDetail(movie.id),
            ),
          );
        },
      ),
    );
  }
}

class _DetailShimmer extends StatelessWidget {
  const _DetailShimmer();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: AppAspectRatio.backdrop,
            child: ShimmerBox(borderRadius: BorderRadius.zero),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 100,
                  child: AspectRatio(
                    aspectRatio: AppAspectRatio.poster,
                    child: ShimmerBox(),
                  ),
                ),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: double.infinity, height: 24),
                      SizedBox(height: AppSpacing.sm),
                      ShimmerBox(width: 140, height: 16),
                      SizedBox(height: AppSpacing.sm),
                      ShimmerBox(width: 180, height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
