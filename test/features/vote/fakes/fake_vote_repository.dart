import 'package:moamoa/features/vote/domain/entities/vote.dart';
import 'package:moamoa/features/vote/domain/entities/vote_responses.dart';
import 'package:moamoa/features/vote/domain/repositories/vote_repository.dart';

/// 테스트용 VoteRepository. 받은 요청을 기록하고, 정해 둔 값을 돌려줍니다.
class FakeVoteRepository implements VoteRepository {
  FakeVoteRepository({this.vote, this.responses, this.createdScheduleId = 21});

  Vote? vote;
  VoteResponses? responses;
  int createdScheduleId;

  /// 지정하면 모든 요청이 이 예외를 던집니다.
  Object? error;

  final List<Map<String, Object?>> createCalls = [];
  final List<Map<String, Object?>> submitCalls = [];
  final List<Map<String, Object?>> confirmCalls = [];

  @override
  Future<int> createVote({
    required int meetingId,
    required String title,
    required DateTime voteDeadlineAt,
    required List<DateTime> meetingTimes,
  }) async {
    if (error != null) throw error!;
    createCalls.add({
      'meetingId': meetingId,
      'title': title,
      'voteDeadlineAt': voteDeadlineAt,
      'meetingTimes': meetingTimes,
    });
    return createdScheduleId;
  }

  @override
  Future<Vote> getVote({
    required int meetingId,
    required int scheduleId,
  }) async {
    if (error != null) throw error!;
    final vote = this.vote;
    if (vote == null) throw StateError('vote 를 정해 두지 않았습니다.');
    return vote;
  }

  @override
  Future<void> submitMyVote({
    required int meetingId,
    required int scheduleId,
    required List<DateTime> meetingTimes,
  }) async {
    if (error != null) throw error!;
    submitCalls.add({
      'meetingId': meetingId,
      'scheduleId': scheduleId,
      'meetingTimes': meetingTimes,
    });
  }

  @override
  Future<VoteResponses> getVoteResponses({
    required int meetingId,
    required int scheduleId,
  }) async {
    if (error != null) throw error!;
    final responses = this.responses;
    if (responses == null) {
      throw StateError('responses 를 정해 두지 않았습니다.');
    }
    return responses;
  }

  @override
  Future<void> confirmSchedule({
    required int meetingId,
    required int scheduleId,
    required DateTime meetingTime,
  }) async {
    if (error != null) throw error!;
    confirmCalls.add({
      'meetingId': meetingId,
      'scheduleId': scheduleId,
      'meetingTime': meetingTime,
    });
  }
}
