import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/features/settings/presentation/providers/settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late SharedPreferencesAsync preferences;
  late ProviderContainer container;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    preferences = SharedPreferencesAsync();
    container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        initialSettingsProvider.overrideWithValue(
          (themeMode: ThemeMode.system, locale: null),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('loadInitialSettings falls back to system defaults', () async {
    final settings = await loadInitialSettings(preferences);

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.locale, isNull);
  });

  test('setThemeMode updates state and survives a reload', () async {
    await container
        .read(themeModeSettingProvider.notifier)
        .setThemeMode(ThemeMode.dark);

    expect(container.read(themeModeSettingProvider), ThemeMode.dark);

    final reloaded = await loadInitialSettings(preferences);
    expect(reloaded.themeMode, ThemeMode.dark);
  });

  test('setLocale updates state and survives a reload', () async {
    await container
        .read(localeSettingProvider.notifier)
        .setLocale(const Locale('th'));

    expect(container.read(localeSettingProvider), const Locale('th'));

    final reloaded = await loadInitialSettings(preferences);
    expect(reloaded.locale, const Locale('th'));
  });

  test('corrupt persisted theme name degrades to system', () async {
    await preferences.setString('settings.themeMode', 'neon');

    final settings = await loadInitialSettings(preferences);

    expect(settings.themeMode, ThemeMode.system);
  });
}
