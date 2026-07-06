import 'package:freezed_annotation/freezed_annotation.dart';

part 'trailer.freezed.dart';

/// A YouTube trailer. Only `type=Trailer, site=YouTube` videos survive the
/// data-layer filter, so `key` is always a YouTube video id.
@freezed
abstract class Trailer with _$Trailer {
  const factory Trailer({required String key, required String name}) = _Trailer;

  const Trailer._();

  String get watchUrl => 'https://www.youtube.com/watch?v=$key';

  String get thumbnailUrl => 'https://img.youtube.com/vi/$key/hqdefault.jpg';
}
