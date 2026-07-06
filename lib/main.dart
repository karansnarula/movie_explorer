import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_explorer/app.dart';
import 'package:movie_explorer/features/settings/presentation/providers/settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Persisted settings are loaded before the first frame so the app never
  // flashes from default theme/locale to the user's choice.
  final preferences = SharedPreferencesAsync();
  final initialSettings = await loadInitialSettings(preferences);

  runApp(
    ProviderScope(
      // Disable Riverpod 3's automatic retry-with-backoff: error handling
      // here is deliberate (typed Failures, cache fallback, explicit retry
      // affordances) — silent background retries would mask failures and
      // re-hit TMDB on non-transient errors like an invalid API key.
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        initialSettingsProvider.overrideWithValue(initialSettings),
      ],
      child: const MovieExplorerApp(),
    ),
  );
}
