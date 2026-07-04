import 'package:flutter/material.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';

/// Discover tab: latest movie trailers (Stage 5).
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabDiscover)),
      body: Center(child: Text(l10n.comingSoon)),
    );
  }
}
