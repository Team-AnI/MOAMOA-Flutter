import 'package:dio/dio.dart';

import '../../../../core/network/api_response_x.dart';
import '../models/confirm_schedule_request.dart';
import '../models/create_vote_request.dart';
import '../models/fetch_vote_request.dart';
import '../models/fetch_vote_responses_request.dart';
import '../models/submit_my_vote_request.dart';
import '../models/vote_model.dart';
import '../models/vote_responses_model.dart';
import 'vote_remote_data_source.dart';

/// 투표 API 를 Dio 로 호출합니다.
///
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
/// 공통 응답의 data 는 core 인터셉터가 꺼내 주므로 `response.data` 를 바로 씁니다.
class VoteRemoteDataSourceImpl implements VoteRemoteDataSource {
  const VoteRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<int> createVote(CreateVoteRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/schedule-votes',
      data: request.toJson(),
    );
    final scheduleId = response.data?['scheduleId'];
    if (scheduleId is! int) throw response.badResponse();
    return scheduleId;
  }

  @override
  Future<VoteModel> fetchVote(FetchVoteRequest request) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/schedules/${request.scheduleId}/candidates',
    );
    final data = response.data;
    if (data == null) throw response.badResponse();
    return VoteModel.fromJson(data);
  }

  @override
  Future<void> submitMyVote(SubmitMyVoteRequest request) async {
    await _dio.put<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/schedules/${request.scheduleId}/votes/me',
      data: request.toJson(),
    );
  }

  @override
  Future<VoteResponsesModel> fetchVoteResponses(
    FetchVoteResponsesRequest request,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/schedules/${request.scheduleId}/vote-responses',
    );
    final data = response.data;
    if (data == null) throw response.badResponse();
    return VoteResponsesModel.fromJson(data);
  }

  @override
  Future<void> confirmSchedule(ConfirmScheduleRequest request) async {
    await _dio.post<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/schedules/${request.scheduleId}/confirmation',
      data: request.toJson(),
    );
  }
}
