import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_explorer/app.dart';

void main() {
  runApp(
    ProviderScope(
      // Disable Riverpod 3's automatic retry-with-backoff: error handling
      // here is deliberate (typed Failures, cache fallback, explicit retry
      // affordances) — silent background retries would mask failures and
      // re-hit TMDB on non-transient errors like an invalid API key.
      retry: (retryCount, error) => null,
      child: const MovieExplorerApp(),
    ),
  );
}
