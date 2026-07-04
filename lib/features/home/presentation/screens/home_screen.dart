import 'package:flutter/material.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';

/// Home tab: trending movies grid with in-place search (Stage 2).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabHome)),
      body: Center(child: Text(l10n.comingSoon)),
    );
  }
}
