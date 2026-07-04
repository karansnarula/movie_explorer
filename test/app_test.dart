import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/app.dart';
import 'package:movie_explorer/features/settings/presentation/screens/settings_screen.dart';

void main() {
  testWidgets('boots to the four-tab shell and switches tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MovieExplorerApp()));
    await tester.pumpAndSettle();

    final navigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    expect(navigationBar.destinations, hasLength(4));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
