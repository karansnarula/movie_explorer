import 'package:dio/dio.dart';
import 'package:movie_explorer/core/config/env.dart';
import 'package:movie_explorer/core/constants/api_constants.dart';

/// Appends the TMDB `api_key` query parameter to every outgoing request so
/// individual data sources never handle credentials.
final class TmdbAuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.queryParameters[ApiConstants.apiKeyQueryParam] = Env.tmdbApiKey;
    handler.next(options);
  }
}
