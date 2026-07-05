import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto.dart';
import 'package:movie_explorer/shared/movies/data/movie_dto_mapper.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('MovieDto.fromJson', () {
    test('parses a full TMDB payload', () {
      final dto = MovieDto.fromJson(const {
        'id': 27205,
        'title': 'Inception',
        'overview': 'A thief…',
        'vote_average': 8.4,
        'poster_path': '/poster.jpg',
        'release_date': '2010-07-16',
      });

      expect(dto.id, 27205);
      expect(dto.voteAverage, 8.4);
      expect(dto.posterPath, '/poster.jpg');
    });

    test('applies defaults for fields TMDB omits on obscure titles', () {
      final dto = MovieDto.fromJson(const {'id': 1, 'title': 'Obscure'});

      expect(dto.overview, isEmpty);
      expect(dto.voteAverage, 0);
      expect(dto.posterPath, isNull);
      expect(dto.releaseDate, isNull);
    });

    test('parses integer vote_average as double', () {
      final dto = MovieDto.fromJson(const {
        'id': 1,
        'title': 'X',
        'vote_average': 7,
      });
      expect(dto.voteAverage, 7.0);
    });
  });

  group('MovieDto.toEntity', () {
    test('maps fields and parses the release date', () {
      final movie = buildMovieDto().toEntity();

      expect(movie.id, 1);
      expect(movie.rating, 8.4);
      expect(movie.releaseDate, DateTime(2010, 7, 16));
    });

    test('maps empty and null release dates to null', () {
      expect(buildMovieDto(releaseDate: '').toEntity().releaseDate, isNull);
      expect(buildMovieDto(releaseDate: null).toEntity().releaseDate, isNull);
    });
  });
}
