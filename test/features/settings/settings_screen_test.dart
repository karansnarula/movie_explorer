import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/l10n/gen/app_localizations.dart';
import 'package:movie_explorer/core/theme/app_theme.dart';
import 'package:movie_explorer/features/settings/presentation/providers/app_version_provider.dart';
import 'package:movie_explorer/features/settings/presentation/providers/settings_providers.dart';
import 'package:movie_explorer/features/settings/presentation/screens/settings_screen.dart';
import 'package:movie_explorer/features/watchlist/di.dart';
import 'package:movie_explorer/features/watchlist/domain/usecases/watchlist_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class MockClearWatchlist extends Mock implements ClearWatchlist {}

void main() {
  late MockClearWatchlist clearWatchlist;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    clearWatchlist = MockClearWatchlist();
    when(() => clearWatchlist()).thenAnswer((_) async => right(unit));
  });

  Widget buildSubject() => ProviderScope(
    retry: (retryCount, error) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(SharedPreferencesAsync()),
      initialSettingsProvider.overrideWithValue(
        (themeMode: ThemeMode.system, locale: null),
      ),
      appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
      clearWatchlistProvider.overrideWithValue(clearWatchlist),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SettingsScreen(),
    ),
  );

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(SettingsScreen)),
      );

  testWidgets('shows the app version', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('1.0.0 (1)'), findsOneWidget);
  });

  testWidgets('selecting dark persists the theme mode', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(
      containerOf(tester).read(themeModeSettingProvider),
      ThemeMode.dark,
    );
  });

  testWidgets('selecting Thai updates the locale', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('ไทย'));
    await tester.pumpAndSettle();

    expect(
      containerOf(tester).read(localeSettingProvider),
      const Locale('th'),
    );
  });

  testWidgets('clear watchlist asks for confirmation first', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clear watchlist'));
    await tester.pumpAndSettle();

    // Cancel does nothing.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => clearWatchlist());

    // Confirm clears and reports via snackbar.
    await tester.tap(find.text('Clear watchlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    verify(() => clearWatchlist()).called(1);
    expect(find.text('Watchlist cleared'), findsOneWidget);
  });
}
