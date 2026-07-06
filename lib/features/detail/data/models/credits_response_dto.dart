import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:movie_explorer/features/detail/domain/entities/cast_member.dart';

part 'credits_response_dto.freezed.dart';
part 'credits_response_dto.g.dart';

@freezed
abstract class CastMemberDto with _$CastMemberDto {
  const factory CastMemberDto({
    required int id,
    required String name,
    @Default('') String character,
    @JsonKey(name: 'profile_path') String? profilePath,
  }) = _CastMemberDto;

  factory CastMemberDto.fromJson(Map<String, dynamic> json) =>
      _$CastMemberDtoFromJson(json);
}

@freezed
abstract class CreditsResponseDto with _$CreditsResponseDto {
  const factory CreditsResponseDto({
    @Default([]) List<CastMemberDto> cast,
  }) = _CreditsResponseDto;

  factory CreditsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$CreditsResponseDtoFromJson(json);
}

extension CreditsResponseDtoMapper on CreditsResponseDto {
  List<CastMember> toEntities() => cast
      .map(
        (member) => CastMember(
          id: member.id,
          name: member.name,
          character: member.character,
          profilePath: member.profilePath,
        ),
      )
      .toList();
}
