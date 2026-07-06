# 🎬 Movie Explorer

A TMDB movie discovery app for Android & iOS — built as a portfolio piece to
demonstrate production-grade Flutter architecture: **Riverpod v3 for state *and*
DI**, clean architecture with a real test pyramid, and an offline-first data
layer on Drift.

[![CI](https://github.com/karansnarula/movie_explorer/actions/workflows/ci.yml/badge.svg)](https://github.com/karansnarula/movie_explorer/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.44.4-027DFD?logo=flutter)
![Tests](https://img.shields.io/badge/tests-69%20passing-success)
![Coverage](https://img.shields.io/badge/coverage-78%25%20(hand--written)-success)

> **Why Riverpod here?** I maintain a separate portfolio app built on
> BLoC + GetIt + Injectable. This project deliberately uses the other dominant
> Flutter stack — Riverpod as both state management and the DI container — to
> demonstrate range across both architectures.

## Screenshots

| Home — trending | In-place search | Movie detail |
|:---:|:---:|:---:|
| ![Home](docs/screenshots/home.png) | ![Search](docs/screenshots/search.png) | ![Detail](docs/screenshots/detail.png) |

| Watchlist | Discover — trailers | Settings (dark, Thai) |
|:---:|:---:|:---:|
| ![Watchlist](docs/screenshots/watchlist.png) | ![Discover](docs/screenshots/discover.png) | ![Settings](docs/screenshots/settings_dark_th.png) |

## Features

- **Home** — trending grid with pull-to-refresh; typing in the search field
  replaces the grid with live, debounced results (400 ms)
- **Detail** — backdrop hero, cast rail, YouTube trailers, similar movies,
  watchlist toggle
- **Watchlist** — fully offline, reactive Drift streams, swipe-to-remove with undo
- **Discover** — latest trailers for now-playing movies, opens in YouTube
- **Settings** — light/dark/system theme and English/ไทย locale, both persisted
  with flash-free startup; clear-watchlist with confirmation
- **Offline-first** — trending serves the local cache when the network is down
  (with an offline banner), and falls back to cache on transient failures
- **Fully localized** — every user-facing string (errors included) in EN + TH

## Architecture

Feature-first clean architecture. Dependencies point inward; the only file that
sees both sides of a feature is its `di.dart` composition root.

```mermaid
graph LR
    subgraph presentation
        W[Widgets] --> N["Notifiers (AsyncValue)"]
    end
    subgraph domain
        U[Use cases] --> R[Repository interfaces]
        E[Entities]
    end
    subgraph data
        RI[Repository impls] --> DS[Retrofit remote / Drift DAOs]
        DTO[DTOs + mappers]
    end
    N --> U
    RI -. implements .-> R
    DS --> DTO
    DTO -. maps to .-> E
```

```
lib/
├── core/            # config, error mapping, network, router, theme tokens, l10n
├── features/
│   └── <feature>/   # data / domain / presentation + di.dart composition root
│       ├── home, detail, watchlist, discover, settings
├── shared/
│   ├── database/    # Drift: tables, DAOs, one app-wide connection
│   └── movies/      # shared kernel: Movie/Trailer entities, DTOs, MovieCard
```

**Data flow:** Retrofit DTO → mapper → domain entity → `Either<Failure, T>` from
the repository → use case → notifier bridges into Riverpod's `AsyncValue` by
throwing the typed `Failure` → widgets render `.when(loading/error/data)` and
localize errors via `failure.toMessage(l10n)`.

## Engineering decisions

The choices a reviewer should ask me about:

- **Riverpod is the DI container.** Providers declare dependencies with
  `ref.watch`, forming a lazy graph; tests substitute any node with
  `overrideWithValue`. No GetIt, no service locator.
- **`Either` at the domain boundary, `AsyncValue` at the UI boundary.** Data
  sources are the only layer that catches exceptions; one `mapDioError` funnel
  classifies `DioException` by type/status into a sealed `Failure` hierarchy.
  Notifiers unwrap `Either` by throwing, so widgets get idiomatic
  `AsyncError` — no double-wrapping.
- **Offline-first where it pays, not everywhere.** Trending is cache-first with
  network refresh and cache fallback on in-flight failures. Detail pages are
  remote-only — cheap to refetch, rarely revisited. Cache *writes* never fail a
  successful fetch.
- **Explicit partial-failure policies.** The detail page fetches four endpoints
  in parallel (Dart record `.wait`); the detail itself is required while
  cast/trailers/similar degrade to empty sections. Discover's n+1 trailer
  lookups (TMDB has no bulk endpoint) are capped at 10, run concurrently, and a
  failed lookup drops one movie instead of the feed.
- **A documented exception to the `Either` rule.** Watchlist *reads* return bare
  reactive `Stream`s — wrapping every emission of local-only data in `Either`
  would push failure handling into every rebuild for what can only be
  programming bugs. Mutations still return `Either`.
- **Shared kernel over duplication.** `Movie`/`Trailer` + their DTOs live in
  `shared/movies` because four features trade in byte-identical TMDB payloads;
  feature-specific payloads (detail, credits) stay feature-local.
- **No silent retries.** Riverpod 3 auto-retries failed providers by default;
  it's disabled at the root because error handling is deliberate — typed
  failures, cache fallback, explicit retry affordances.
- **Secrets never touch the repo.** Config is injected via
  `--dart-define-from-file`; a single `Env` accessor owns
  `String.fromEnvironment`. CI runs with a dummy config.
- **Design tokens, no magic numbers.** Spacing/radii on a 4-pt scale
  (`AppSpacing`), semantic colors as a `ThemeExtension` — widgets never touch
  `Colors.*`.

## Tech stack

| Concern | Choice |
|---|---|
| State + DI | flutter_riverpod v3 + riverpod_generator (`@riverpod`) |
| Models | freezed v3 + json_serializable |
| Networking | dio + retrofit, auth via interceptor |
| Functional errors | fpdart (`Either<Failure, T>`) |
| Navigation | go_router (`StatefulShellRoute.indexedStack`) |
| Local database | drift (SQLite) — cache + watchlist |
| Preferences | shared_preferences (`SharedPreferencesAsync`) |
| Images | cached_network_image (TMDB size buckets) |
| Localization | flutter_localizations + intl (ARB, en/th) |
| Lints | very_good_analysis + riverpod_lint |
| Testing | flutter_test + mocktail (+ drift in-memory, golden tags) |

## Getting started

Toolchain is [FVM](https://fvm.app)-managed — Flutter 3.44.4 / Dart 3.12.2.

```bash
fvm flutter pub get
dart run build_runner build --delete-conflicting-outputs   # codegen
fvm flutter gen-l10n                                        # localizations
```

**TMDB API key** (free at [themoviedb.org](https://www.themoviedb.org/settings/api)):

```bash
cp config/dev.json.example config/dev.json   # then paste your key into it
fvm flutter run --dart-define-from-file=config/dev.json
```

Using **Android Studio**? Add `--dart-define-from-file=config/dev.json` under
*Run → Edit Configurations → Additional run args* — compile-time defines are
baked in at build time, so a hot restart won't pick up config changes.

## Testing

A real pyramid — 69 tests: use cases and repositories (unit, with the
online/offline/error matrix), notifiers (`ProviderContainer` +
`AsyncValue`-sequence assertions), widgets (provider overrides, no real HTTP),
and a golden for `MovieCard`. **78% line coverage on hand-written code**
(generated files excluded).

```bash
fvm flutter test                        # everything except goldens run in CI
fvm flutter test --coverage
fvm flutter test --update-goldens --tags golden   # regenerate golden baselines
```

Golden baselines are font-rendering sensitive across machines, so they're
tagged and excluded in CI (`--exclude-tags golden`) — generated and verified
locally instead.

Notable test infrastructure: Drift repositories run against real in-memory
SQLite (`NativeDatabase.memory()`), preferences use
`InMemorySharedPreferencesAsync`, an injectable clock makes timestamp ordering
deterministic, and the search debounce duration is a provider overridden to
zero in tests.

## CI

Every push/PR to `develop`/`main` runs: pub get → build_runner → gen-l10n →
`dart format` check → `flutter analyze` → `flutter test` on a pinned Flutter
version ([ci.yml](.github/workflows/ci.yml)).
