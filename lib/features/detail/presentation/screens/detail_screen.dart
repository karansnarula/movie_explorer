import 'package:flutter/material.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';

/// Movie detail (pushed over the tab shell): backdrop, cast, trailers,
/// similar movies, watchlist FAB (Stage 3).
class DetailScreen extends StatelessWidget {
  const DetailScreen({required this.movieId, super.key});

  final int movieId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('#$movieId')),
      body: Center(child: Text(context.l10n.comingSoon)),
    );
  }
}
