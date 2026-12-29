import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/vote/domain/entities/vote_member_response.dart';

part 'vote_member_response_model.freezed.dart';
part 'vote_member_response_model.g.dart';

/// 구성원별 투표 참여 응답 모델 (5-4 members 의 항목). 제출 시각은 ISO-8601 문자열이 DateTime 으로 바뀝니다.
@freezed
abstract class VoteMemberResponseModel with _$VoteMemberResponseModel {
  const factory VoteMemberResponseModel({
    required int memberId,
    @JsonKey(readValue: _readUserName) String? userName,

    /// LIGHT_BLUE · GRAY · BLUE · DARK. 회원 기능이 서버에 들어가기 전에는 없습니다.
    String? profileColor,
    required bool responded,

    /// 마지막 제출 시각. 제출하지 않았으면 null 입니다.
    DateTime? submittedAt,
  }) = _VoteMemberResponseModel;

  factory VoteMemberResponseModel.fromJson(Map<String, dynamic> json) =>
      _$VoteMemberResponseModelFromJson(json);
}

/// 명세는 userName 입니다. v0.1.0 에서 관찰한 이전 응답(nickname)과 호환하려고 함께 읽습니다.
Object? _readUserName(Map<dynamic, dynamic> json, String key) =>
    json['userName'] ?? json['nickname'];

extension VoteMemberResponseModelX on VoteMemberResponseModel {
  VoteMemberResponse toEntity() => VoteMemberResponse(
    memberId: memberId,
    userName: userName,
    profileColor: ProfileColor.fromServer(profileColor),
    responded: responded,
    submittedAt: submittedAt,
  );
}
