# CLAUDE.md

Guidance for working in **Movie Explorer** — a TMDB movie app (Android/iOS) built as a
senior-level portfolio piece. It deliberately uses **Riverpod for state _and_ DI** because
the author has a separate BLoC + GetIt portfolio; this one shows range. Don't reintroduce
BLoC/GetIt.

## Commands

```bash
# Toolchain is FVM-managed (Flutter 3.44.4 / Dart 3.12.2). `flutter` is NOT on PATH — use fvm.
fvm flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Freezed/Riverpod/Retrofit/Drift/json
fvm flutter gen-l10n                                        # after editing .arb files
fvm flutter run --dart-define-from-file=config/dev.json     # secrets live here (gitignored)
fvm flutter analyze
fvm flutter test [--coverage] [--update-goldens]
```

## Configuration

Config is injected via `--dart-define-from-file`; **no secret is committed**.
`config/dev.json` is gitignored, `config/dev.json.example` is the template.
Keys: `ENV, APP_NAME, TMDB_BASE_URL, TMDB_API_KEY, TMDB_IMAGE_BASE_URL`. Only one typed
accessor (`Env`/`AppConfig`) may call `String.fromEnvironment`.

## Stack

Riverpod v3 (`@riverpod` codegen) · Freezed v3 · Dio + Retrofit · fpdart · go_router ·
Drift (SQLite) · shared_preferences · cached_network_image · connectivity_plus ·
url_launcher · package_info_plus · flutter_localizations/intl · mocktail.

## Architecture

Feature-first, three layers, dependencies point inward (presentation → domain ← data):

- **domain/** — pure Dart: Freezed entities, abstract repo interfaces, use cases. No
  flutter/dio/drift/json imports.
- **data/** — DTOs (`fromJson`), Retrofit sources, Drift DAOs, repo impls. **Only layer that
  catches exceptions → `Failure`.** DTO→entity mapping lives here (extension mappers).
- **presentation/** — Riverpod providers/notifiers, screens, widgets. Sees domain only.

Layout: `lib/core/{config,constants,error,l10n,network,router,services,theme,widgets}`,
`lib/features/<feature>/{data,domain,presentation}` (+ per-feature `di.dart`
composition root — the only file that sees both domain and data), and
`lib/shared/{database,movies}` — `shared/movies` is the shared kernel
(`Movie`/`Trailer` entities, DTOs, `MovieCard`) used by home/detail/discover/
watchlist. Cross-feature use goes through another feature's `di.dart` + domain
(e.g. detail's FAB and settings' clear both consume watchlist use cases).
Features: `home` (trending + in-place debounced search), `discover` (trailers),
`detail`, `watchlist`, `settings`.

## Non-obvious rules (get these right)

- **Freezed v3 syntax:** `@freezed abstract class X with _$X` (not the old `class X ...`);
  unions/`Failure`-style use `sealed`.
- **Errors:** `Failure` is a plain Dart 3 `sealed` class. Data sources map `DioException`
  **by type/status** via one `mapDioError` helper — never surface `e.toString()` to the UI.
  Repos return `Future<Either<Failure, T>>`. UI localizes via `Failure.toMessage(l10n)`.
- **Riverpod v3:** `Ref` is a single non-generic type (no per-provider `FooRef`). Wire DI
  with `ref.watch` so overrides propagate. Notifiers bridge `Either`→`AsyncValue` with
  `fold((f) => throw f, (v) => v)`; widgets use `.when(...)` and never re-wrap `Either`.
- **Riverpod v3 gotchas (learned the hard way):** v3 auto-retries failed providers with
  backoff — disabled app-wide (`ProviderScope(retry: (_, _) => null)` in `main.dart`);
  mirror it in every test `ProviderContainer`/`ProviderScope` or error tests hang.
  `valueOrNull` is gone — `.value` is the null-safe accessor. In container tests, hold a
  `container.listen(...)` subscription or autoDispose kills the provider mid-`await`.
  Debounce = rebuild-per-keystroke + `onDispose`-abort before the fetch (see
  `movie_search_provider.dart`); override `searchDebounceDurationProvider` to zero in tests.
- **Networking:** `api_key` is added by an interceptor, not per-call. Drift DB is a
  `@Riverpod(keepAlive: true)` singleton; watchlist screen watches reactive `Stream` queries.
- **Offline-first:** read paths are cache-first, refresh when online, fall back to cache on
  transient `DioException` before returning a `Failure`.
- **Local-reactive exception:** watchlist reads return bare `Stream`s (mutations still
  return `Either`) — wrapping every emission of local-only data in Either poisons UI
  consumers for errors that can only be programming bugs. Documented on the interface.
- **Partial-failure policy:** detail page aggregates 4 calls in parallel (`(f1, f2, ...).wait`
  on a record) — the detail itself is required, cast/trailers/similar degrade to empty.
  Discover is n+1 by TMDB API shape: lookups capped at 10, concurrent, a failed lookup
  drops that movie instead of failing the feed.
- **Settings:** `SharedPreferencesAsync`; initial theme/locale are read in `main()` before
  `runApp` and seeded via provider overrides (no first-frame flash). The
  `sharedPreferences`/`initialSettings` providers throw unless overridden — tests must
  override them.
- **Routing:** `StatefulShellRoute.indexedStack` for the 4 tabs; detail is pushed `/movie/:id`.
- **L10n:** every user-facing string (errors included) comes from ARB — no hardcoded copy.

## TMDB

Base `https://api.themoviedb.org/3`, images `https://image.tmdb.org/t/p/{size}/{path}`
(poster `w500`, backdrop `w780`, profile `w185`). Endpoints: `/trending/movie/week`,
`/movie/now_playing`, `/movie/top_rated`, `/search/movie?query=`, `/movie/{id}`,
`/movie/{id}/{credits,videos,similar}`. Videos filtered to `type=Trailer, site=YouTube`.

## Testing & CI

Real pyramid: unit (use cases w/ mock repo; repo online/offline/error; `mapDioError`;
mappers) → notifier (`ProviderContainer` + `overrideWith`, assert `AsyncValue` sequence) →
widget → a few goldens. Mock with `mocktail`. Drift repos test against
`AppDatabase.forTesting(NativeDatabase.memory())`; prefs tests set
`SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty()`.
Widget tests avoid real HTTP via poster-less fixtures; unavoidable thumbnails use
`network_image_mock` + **bounded pumps** (shimmer placeholders animate forever — never
`pumpAndSettle` a loading image; lazily-built slivers need `scrollUntilVisible`).
Goldens are font-render-sensitive: commit
locally and **tag** them so CI skips (`--exclude-tags golden`) unless on a pinned image.
CI (`ci.yml`, push/PR to develop/main): pub get → build_runner → gen-l10n → format check →
analyze → test.

## Conventions

Single quotes, trailing commas, `child:`/`children:` last. All models Freezed, all providers
`@riverpod`. No `print` (use `debugPrint`/logging interceptor). Generated files
(`*.g.dart`, `*.freezed.dart`) are analysis-excluded and never hand-edited. Keep
`analyze` + `test` green before every commit.
