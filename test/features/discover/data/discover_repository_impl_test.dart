import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_explorer/core/error/failures.dart';
import 'package:movie_explorer/features/discover/data/datasources/discover_remote_data_source.dart';
import 'package:movie_explorer/features/discover/data/repositories/discover_repository_impl.dart';
import 'package:movie_explorer/shared/movies/data/video_dto.dart';

import '../../../helpers/fixtures.dart';

class MockRemote extends Mock implements DiscoverRemoteDataSource {}

void main() {
  late MockRemote remote;
  late DiscoverRepositoryImpl repository;

  setUp(() {
    remote = MockRemote();
    repository = DiscoverRepositoryImpl(remote);
  });

  DioException timeout() => DioException(
    requestOptions: RequestOptions(path: '/movie/now_playing'),
    type: DioExceptionType.connectionTimeout,
  );

  const trailerVideos = VideosResponseDto(
    results: [
      VideoDto(key: 'yt1', name: 'Trailer', site: 'YouTube', type: 'Trailer'),
    ],
  );
  const teaserOnly = VideosResponseDto(
    results: [
      VideoDto(key: 'yt2', name: 'Teaser', site: 'YouTube', type: 'Teaser'),
    ],
  );

  test(
    'pairs movies with trailers, dropping failures and trailer-less',
    () async {
      when(() => remote.getNowPlaying()).thenAnswer(
        (_) async => buildMoviePage(
          results: [
            buildMovieDto(),
            buildMovieDto(id: 2, title: 'No Trailer'),
            buildMovieDto(id: 3, title: 'Lookup Fails'),
          ],
        ),
      );
      when(() => remote.getVideos(1)).thenAnswer((_) async => trailerVideos);
      when(() => remote.getVideos(2)).thenAnswer((_) async => teaserOnly);
      when(() => remote.getVideos(3)).thenThrow(timeout());

      final result = await repository.getLatestTrailers();

      final items = result.getRight().toNullable()!;
      expect(items, hasLength(1));
      expect(items.single.movie.title, 'Inception');
      expect(items.single.trailer.key, 'yt1');
    },
  );

  test('caps video lookups at ten movies', () async {
    when(() => remote.getNowPlaying()).thenAnswer(
      (_) async => buildMoviePage(
        results: [
          for (var id = 1; id <= 15; id++) buildMovieDto(id: id),
        ],
      ),
    );
    when(
      () => remote.getVideos(any()),
    ).thenAnswer((_) async => trailerVideos);

    await repository.getLatestTrailers();

    verify(() => remote.getVideos(any())).called(10);
  });

  test('maps a failed now_playing call to a typed failure', () async {
    when(() => remote.getNowPlaying()).thenThrow(timeout());

    final result = await repository.getLatestTrailers();

    expect(result.getLeft().toNullable(), isA<TimeoutFailure>());
  });
}
