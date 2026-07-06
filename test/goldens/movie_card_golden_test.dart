// Golden baselines are font-rendering sensitive: generate and verify on the
// same machine (flutter test --update-goldens --tags golden). CI excludes
// this tag — see dart_test.yaml and ci.yml.
@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/core/theme/app_theme.dart';
import 'package:movie_explorer/shared/movies/presentation/widgets/movie_card.dart';

import '../helpers/fixtures.dart';

void main() {
  testWidgets('MovieCard — light theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              height: 320,
              // Poster-less fixture renders the fallback icon — fully
              // deterministic, no network involved.
              child: MovieCard(movie: buildMovie(posterPath: null)),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byType(MovieCard),
      matchesGoldenFile('goldens/movie_card_light.png'),
    );
  });
}
