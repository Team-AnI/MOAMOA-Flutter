import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/vote/domain/entities/vote_candidate.dart';

part 'vote_candidate_model.freezed.dart';
part 'vote_candidate_model.g.dart';

/// 투표 후보 응답 모델 (5-2 candidates 의 항목). 후보 시간은 ISO-8601 문자열이 DateTime 으로 바뀝니다.
@freezed
abstract class VoteCandidateModel with _$VoteCandidateModel {
  const factory VoteCandidateModel({
    required DateTime meetingTime,
    required int availableCount,
    required bool selectedByMe,
  }) = _VoteCandidateModel;

  factory VoteCandidateModel.fromJson(Map<String, dynamic> json) =>
      _$VoteCandidateModelFromJson(json);
}

extension VoteCandidateModelX on VoteCandidateModel {
  VoteCandidate toEntity() => VoteCandidate(
    meetingTime: meetingTime,
    availableCount: availableCount,
    selectedByMe: selectedByMe,
  );
}
