import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:movie_explorer/core/config/env.dart';
import 'package:movie_explorer/core/constants/api_constants.dart';
import 'package:movie_explorer/core/network/interceptors/tmdb_auth_interceptor.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dio_provider.g.dart';

/// Shared HTTP client for all TMDB data sources.
///
/// Authentication is handled by [TmdbAuthInterceptor]; request/response
/// logging is enabled in debug builds only.
@riverpod
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.tmdbBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
    ),
  );

  dio.interceptors.add(TmdbAuthInterceptor());
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(logPrint: (message) => debugPrint('$message')),
    );
  }

  ref.onDispose(dio.close);
  return dio;
}
