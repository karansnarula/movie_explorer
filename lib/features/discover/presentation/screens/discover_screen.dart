import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_explorer/core/error/failure_messages.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';
import 'package:movie_explorer/core/services/external_link_opener.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/core/widgets/empty_state.dart';
import 'package:movie_explorer/core/widgets/error_retry.dart';
import 'package:movie_explorer/core/widgets/shimmer_box.dart';
import 'package:movie_explorer/features/discover/presentation/providers/latest_trailers_provider.dart';
import 'package:movie_explorer/features/discover/presentation/widgets/trailer_card.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trailersAsync = ref.watch(latestTrailersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabDiscover)),
      body: trailersAsync.when(
        loading: () => const _DiscoverShimmer(),
        error: (error, _) => ErrorRetry(
          message: error is Failure
              ? error.toMessage(l10n)
              : l10n.errorUnexpected,
          onRetry: () => ref.invalidate(latestTrailersProvider),
        ),
        data: (trailers) => trailers.isEmpty
            ? EmptyState(
                icon: Icons.movie_filter_outlined,
                title: l10n.discoverEmpty,
              )
            : RefreshIndicator(
                onRefresh: () => ref.refresh(latestTrailersProvider.future),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: trailers.length,
                  separatorBuilder: (context, _) =>
                      const SizedBox(height: AppSpacing.lg),
                  itemBuilder: (context, index) {
                    final item = trailers[index];
                    return TrailerCard(
                      item: item,
                      onTap: () => unawaited(
                        ref
                            .read(externalLinkOpenerProvider)
                            .open(item.trailer.watchUrl),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

class _DiscoverShimmer extends StatelessWidget {
  const _DiscoverShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: 3,
      separatorBuilder: (context, _) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, _) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: AppAspectRatio.backdrop,
            child: ShimmerBox(),
          ),
          SizedBox(height: AppSpacing.sm),
          ShimmerBox(width: 180, height: 16),
          SizedBox(height: AppSpacing.xs),
          ShimmerBox(width: 120, height: 12),
        ],
      ),
    );
  }
}
