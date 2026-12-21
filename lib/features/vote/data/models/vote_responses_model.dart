import 'package:freezed_annotation/freezed_annotation.dart';

import 'vote_member_response_model.dart';

part 'vote_responses_model.freezed.dart';
part 'vote_responses_model.g.dart';

/// 투표 참여 현황 응답 모델 (5-4)
@freezed
abstract class VoteResponsesModel with _$VoteResponsesModel {
  const factory VoteResponsesModel({
    required int memberCount,
    required int respondedCount,
    required List<VoteMemberResponseModel> members,
  }) = _VoteResponsesModel;

  factory VoteResponsesModel.fromJson(Map<String, dynamic> json) =>
      _$VoteResponsesModelFromJson(json);
}
