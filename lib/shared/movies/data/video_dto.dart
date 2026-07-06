import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:movie_explorer/shared/movies/domain/trailer.dart';

part 'video_dto.freezed.dart';
part 'video_dto.g.dart';

@freezed
abstract class VideoDto with _$VideoDto {
  const factory VideoDto({
    required String key,
    @Default('') String name,
    @Default('') String site,
    @Default('') String type,
  }) = _VideoDto;

  factory VideoDto.fromJson(Map<String, dynamic> json) =>
      _$VideoDtoFromJson(json);
}

@freezed
abstract class VideosResponseDto with _$VideosResponseDto {
  const factory VideosResponseDto({@Default([]) List<VideoDto> results}) =
      _VideosResponseDto;

  factory VideosResponseDto.fromJson(Map<String, dynamic> json) =>
      _$VideosResponseDtoFromJson(json);
}

extension VideosResponseDtoMapper on VideosResponseDto {
  /// TMDB mixes teasers, clips and featurettes from several sites; the app
  /// only ever plays YouTube trailers.
  List<Trailer> toTrailers() => results
      .where((video) => video.type == 'Trailer' && video.site == 'YouTube')
      .map((video) => Trailer(key: video.key, name: video.name))
      .toList();
}
