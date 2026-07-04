import 'package:flutter/material.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';

/// Watchlist tab: locally saved movies, fully offline (Stage 4).
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabWatchlist)),
      body: Center(child: Text(l10n.comingSoon)),
    );
  }
}
