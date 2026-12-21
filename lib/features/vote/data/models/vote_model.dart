import 'package:freezed_annotation/freezed_annotation.dart';

import 'vote_candidate_model.dart';

part 'vote_model.freezed.dart';
part 'vote_model.g.dart';

/// 투표 조회 응답 모델 (5-2). 마감 일시는 ISO-8601 문자열이 DateTime 으로 바뀝니다.
@freezed
abstract class VoteModel with _$VoteModel {
  const factory VoteModel({
    required int scheduleId,
    required String title,

    /// VOTING / CONFIRMED / CANCELED
    required String status,
    required DateTime voteDeadlineAt,
    required bool votingOpen,
    required int memberCount,
    required int respondedCount,
    required bool myResponded,
    required List<VoteCandidateModel> candidates,
  }) = _VoteModel;

  factory VoteModel.fromJson(Map<String, dynamic> json) =>
      _$VoteModelFromJson(json);
}
