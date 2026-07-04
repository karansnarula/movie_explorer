/// Networking constants shared by the Dio client and interceptors.
///
/// Endpoint paths live in the Retrofit clients (`@GET('/trending/movie/week')`)
/// where they are self-documenting; only cross-cutting values belong here.
abstract final class ApiConstants {
  /// Query parameter TMDB uses for API-key authentication.
  static const apiKeyQueryParam = 'api_key';

  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);
}
