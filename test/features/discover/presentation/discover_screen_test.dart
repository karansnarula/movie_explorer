import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/core/l10n/gen/app_localizations.dart';
import 'package:movie_explorer/core/services/external_link_opener.dart';
import 'package:movie_explorer/core/theme/app_theme.dart';
import 'package:movie_explorer/core/widgets/empty_state.dart';
import 'package:movie_explorer/core/widgets/error_retry.dart';
import 'package:movie_explorer/features/discover/di.dart';
import 'package:movie_explorer/features/discover/domain/entities/movie_trailer.dart';
import 'package:movie_explorer/features/discover/domain/usecases/get_latest_trailers.dart';
import 'package:movie_explorer/features/discover/presentation/screens/discover_screen.dart';
import 'package:network_image_mock/network_image_mock.dart';

import '../../../helpers/fixtures.dart';

class MockGetLatestTrailers extends Mock implements GetLatestTrailers {}

class MockExternalLinkOpener extends Mock implements ExternalLinkOpener {}

void main() {
  late MockGetLatestTrailers useCase;
  late MockExternalLinkOpener opener;

  setUp(() {
    useCase = MockGetLatestTrailers();
    opener = MockExternalLinkOpener();
    when(() => opener.open(any())).thenAnswer((_) async => true);
  });

  Widget buildSubject() => ProviderScope(
    retry: (retryCount, error) => null,
    overrides: [
      getLatestTrailersProvider.overrideWithValue(useCase),
      externalLinkOpenerProvider.overrideWithValue(opener),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const DiscoverScreen(),
    ),
  );

  MovieTrailer buildItem() =>
      MovieTrailer(movie: buildMovie(), trailer: buildTrailer());

  testWidgets('renders trailer cards and opens YouTube on tap', (tester) async {
    when(() => useCase()).thenAnswer((_) async => right([buildItem()]));

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(buildSubject());
      // Bounded pumps: the shimmer image placeholder animates forever, so
      // pumpAndSettle would never return.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Inception'), findsOneWidget);

      await tester.tap(find.text('Inception'));
      verify(
        () => opener.open('https://www.youtube.com/watch?v=abc123'),
      ).called(1);
    });
  });

  testWidgets('shows the empty state when no trailers exist', (tester) async {
    when(() => useCase()).thenAnswer((_) async => right(const []));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('No trailers right now'), findsOneWidget);
  });

  testWidgets('shows a retryable error on failure', (tester) async {
    when(
      () => useCase(),
    ).thenAnswer((_) async => left(const NetworkFailure()));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.byType(ErrorRetry), findsOneWidget);
    expect(find.text('No internet connection'), findsOneWidget);
  });
}
