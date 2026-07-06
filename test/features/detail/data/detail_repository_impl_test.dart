import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/detail/data/datasources/detail_remote_data_source.dart';
import 'package:movie_explorer/features/detail/data/models/credits_response_dto.dart';
import 'package:movie_explorer/features/detail/data/models/movie_detail_dto.dart';
import 'package:movie_explorer/features/detail/data/repositories/detail_repository_impl.dart';
import 'package:movie_explorer/shared/movies/data/video_dto.dart';

import '../../../helpers/fixtures.dart';

class MockRemote extends Mock implements DetailRemoteDataSource {}

void main() {
  late MockRemote remote;
  late DetailRepositoryImpl repository;

  setUp(() {
    remote = MockRemote();
    repository = DetailRepositoryImpl(remote);
  });

  DioException notFound() => DioException(
    requestOptions: RequestOptions(path: '/movie/1'),
    type: DioExceptionType.badResponse,
    response: Response<void>(
      requestOptions: RequestOptions(path: '/movie/1'),
      statusCode: 404,
    ),
  );

  test('maps the detail DTO, normalizing zero runtime to null', () async {
    when(() => remote.getMovieDetail(any())).thenAnswer(
      (_) async => const MovieDetailDto(
        id: 1,
        title: 'Inception',
        runtime: 0,
        genres: [GenreDto(id: 28, name: 'Action')],
      ),
    );

    final result = await repository.getMovieDetail(1);

    final detail = result.getRight().toNullable()!;
    expect(detail.runtimeMinutes, isNull);
    expect(detail.genres, ['Action']);
  });

  test('maps DioExceptions to typed failures', () async {
    when(() => remote.getMovieDetail(any())).thenThrow(notFound());

    final result = await repository.getMovieDetail(1);

    expect(result.getLeft().toNullable(), isA<NotFoundFailure>());
  });

  test('keeps only YouTube trailers from the videos endpoint', () async {
    when(() => remote.getVideos(any())).thenAnswer(
      (_) async => const VideosResponseDto(
        results: [
          VideoDto(
            key: 'yt1',
            name: 'Trailer',
            site: 'YouTube',
            type: 'Trailer',
          ),
          VideoDto(key: 'yt2', name: 'Teaser', site: 'YouTube', type: 'Teaser'),
          VideoDto(key: 'v1', name: 'Trailer', site: 'Vimeo', type: 'Trailer'),
        ],
      ),
    );

    final result = await repository.getTrailers(1);

    final trailers = result.getRight().toNullable()!;
    expect(trailers, hasLength(1));
    expect(trailers.single.key, 'yt1');
    expect(trailers.single.watchUrl, contains('youtube.com/watch?v=yt1'));
  });

  test('maps credits and similar movies', () async {
    when(() => remote.getCredits(any())).thenAnswer(
      (_) async => const CreditsResponseDto(
        cast: [CastMemberDto(id: 10, name: 'Leo', character: 'Cobb')],
      ),
    );
    when(
      () => remote.getSimilar(any()),
    ).thenAnswer((_) async => buildMoviePage());

    final credits = await repository.getCredits(1);
    final similar = await repository.getSimilar(1);

    expect(credits.getRight().toNullable()!.single.name, 'Leo');
    expect(similar.getRight().toNullable()!.single.title, 'Inception');
  });
}
