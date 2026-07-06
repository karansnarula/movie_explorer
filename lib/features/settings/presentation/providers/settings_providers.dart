import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_providers.g.dart';

const _themeModeKey = 'settings.themeMode';
const _localeKey = 'settings.locale';

/// Settings persisted across launches. `locale == null` means "follow the
/// system" (never explicitly chosen).
typedef InitialSettings = ({ThemeMode themeMode, Locale? locale});

/// Read once in `main()` before `runApp` so the first frame already has the
/// right theme/locale — no flash from default to persisted values.
Future<InitialSettings> loadInitialSettings(
  SharedPreferencesAsync preferences,
) async {
  final themeName = await preferences.getString(_themeModeKey);
  final localeCode = await preferences.getString(_localeKey);
  return (
    themeMode: ThemeMode.values.asNameMap()[themeName] ?? ThemeMode.system,
    locale: localeCode == null ? null : Locale(localeCode),
  );
}

/// Both overridden in `main()` (and in tests); never built from the recipe.
@Riverpod(keepAlive: true)
SharedPreferencesAsync sharedPreferences(Ref ref) =>
    throw UnimplementedError('Overridden in main()');

@Riverpod(keepAlive: true)
InitialSettings initialSettings(Ref ref) =>
    throw UnimplementedError('Overridden in main()');

@riverpod
class ThemeModeSetting extends _$ThemeModeSetting {
  @override
  ThemeMode build() => ref.watch(initialSettingsProvider).themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_themeModeKey, mode.name);
  }
}

@riverpod
class LocaleSetting extends _$LocaleSetting {
  @override
  Locale? build() => ref.watch(initialSettingsProvider).locale;

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_localeKey, locale.languageCode);
  }
}
