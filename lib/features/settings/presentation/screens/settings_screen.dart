import 'package:flutter/material.dart';
import 'package:movie_explorer/core/l10n/l10n.dart';

/// Settings tab: theme, locale, app info (Stage 6).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabSettings)),
      body: Center(child: Text(l10n.comingSoon)),
    );
  }
}
