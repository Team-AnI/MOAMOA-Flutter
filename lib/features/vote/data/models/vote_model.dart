import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/vote/domain/entities/vote.dart';
import 'package:moamoa/features/vote/domain/entities/vote_status.dart';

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

extension VoteModelX on VoteModel {
  Vote toEntity() => Vote(
    scheduleId: scheduleId,
    title: title,
    status: _status,
    voteDeadlineAt: voteDeadlineAt,
    votingOpen: votingOpen,
    memberCount: memberCount,
    respondedCount: respondedCount,
    myResponded: myResponded,
    candidates: candidates.map((candidate) => candidate.toEntity()).toList(),
  );

  /// 투표 조회(5-2)는 투표로 만든 일정만 돌려주므로 상태는 VOTING·CONFIRMED·CANCELED 중 하나입니다.
  /// 모르는 값이면 FormatException 을 던져 Repository 가 `AppFailure.unexpected` 로 바꾸게 합니다.
  VoteStatus get _status => switch (status) {
    'VOTING' => VoteStatus.voting,
    'CONFIRMED' => VoteStatus.confirmed,
    'CANCELED' => VoteStatus.canceled,
    _ => throw FormatException('알 수 없는 투표 상태입니다: $status'),
  };
}
