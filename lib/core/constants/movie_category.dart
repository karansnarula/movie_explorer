/// Movie list categories the app caches. Pure Dart so both the domain layer
/// and the Drift schema (`textEnum<MovieCategory>()`) can reference it.
enum MovieCategory { trending, nowPlaying, topRated }
