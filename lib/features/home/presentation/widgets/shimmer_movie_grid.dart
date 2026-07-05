import 'package:flutter/material.dart';
import 'package:movie_explorer/core/theme/app_spacing.dart';
import 'package:movie_explorer/core/widgets/shimmer_box.dart';
import 'package:movie_explorer/features/home/presentation/widgets/movie_grid.dart';

/// Loading skeleton mirroring [MovieGrid]'s layout so content doesn't jump
/// when real data arrives.
class ShimmerMovieGrid extends StatelessWidget {
  const ShimmerMovieGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: MovieGrid.gridDelegate,
      itemCount: 8,
      itemBuilder: (context, index) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: ShimmerBox(width: double.infinity)),
          SizedBox(height: AppSpacing.sm),
          ShimmerBox(width: 96, height: 14),
          SizedBox(height: AppSpacing.xs),
          ShimmerBox(width: 56, height: 12),
        ],
      ),
    );
  }
}
