import 'package:dio/dio.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/dio_exception_mapper.dart';

import '../../domain/entities/vote.dart';
import '../../domain/entities/vote_responses.dart';
import '../../domain/repositories/vote_repository.dart';
import '../datasources/vote_remote_data_source.dart';
import '../models/confirm_schedule_request.dart';
import '../models/create_vote_request.dart';
import '../models/fetch_vote_request.dart';
import '../models/fetch_vote_responses_request.dart';
import '../models/submit_my_vote_request.dart';
import '../models/vote_model.dart';
import '../models/vote_responses_model.dart';

/// 투표 Repository 구현체. 도메인 값을 DataSource 요청으로, 응답 모델을 Entity 로 바꿉니다.
///
/// - `DioException` 은 [DioExceptionMapperX.toAppFailure] 로 [AppFailure] 로 바꿉니다.
/// - 응답을 받았지만 모델·Entity 로 바꾸지 못하면(필드 타입·값 형식, 모르는 투표 상태) [UnexpectedFailure] 입니다.
class VoteRepositoryImpl implements VoteRepository {
  const VoteRepositoryImpl({required VoteRemoteDataSource voteRemoteDataSource})
    : _voteRemoteDataSource = voteRemoteDataSource;

  final VoteRemoteDataSource _voteRemoteDataSource;

  @override
  Future<int> createVote({
    required int meetingId,
    required String title,
    required DateTime voteDeadlineAt,
    required List<DateTime> meetingTimes,
  }) {
    return _guard(
      () => _voteRemoteDataSource.createVote(
        CreateVoteRequest(
          meetingId: meetingId,
          title: title,
          voteDeadlineAt: voteDeadlineAt,
          meetingTimes: meetingTimes,
        ),
      ),
    );
  }

  @override
  Future<Vote> getVote({required int meetingId, required int scheduleId}) {
    return _guard(() async {
      final vote = await _voteRemoteDataSource.fetchVote(
        FetchVoteRequest(meetingId: meetingId, scheduleId: scheduleId),
      );
      return vote.toEntity();
    });
  }

  @override
  Future<void> submitMyVote({
    required int meetingId,
    required int scheduleId,
    required List<DateTime> meetingTimes,
  }) {
    return _guard(
      () => _voteRemoteDataSource.submitMyVote(
        SubmitMyVoteRequest(
          meetingId: meetingId,
          scheduleId: scheduleId,
          meetingTimes: meetingTimes,
        ),
      ),
    );
  }

  @override
  Future<VoteResponses> getVoteResponses({
    required int meetingId,
    required int scheduleId,
  }) {
    return _guard(() async {
      final responses = await _voteRemoteDataSource.fetchVoteResponses(
        FetchVoteResponsesRequest(meetingId: meetingId, scheduleId: scheduleId),
      );
      return responses.toEntity();
    });
  }

  @override
  Future<void> confirmSchedule({
    required int meetingId,
    required int scheduleId,
    required DateTime meetingTime,
  }) {
    return _guard(
      () => _voteRemoteDataSource.confirmSchedule(
        ConfirmScheduleRequest(
          meetingId: meetingId,
          scheduleId: scheduleId,
          meetingTime: meetingTime,
        ),
      ),
    );
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toAppFailure();
    } on TypeError {
      // data 를 모델로 바꾸다 필드 타입이 다르거나 값이 없어 실패한 경우
      throw const AppFailure.unexpected();
    } on FormatException {
      // 날짜 형식이 다르거나 모르는 투표 상태라 바꾸지 못한 경우
      throw const AppFailure.unexpected();
    }
  }
}
