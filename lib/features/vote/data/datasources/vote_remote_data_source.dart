import '../models/create_vote_request.dart';

/// 투표 API 호출
abstract interface class VoteRemoteDataSource {
  /// POST /v1/meetings/{meetingId}/schedule-votes. 투표로 만든 일정의 id 를 반환합니다.
  Future<int> createVote(CreateVoteRequest request);
}
