import 'package:dio/dio.dart';

import '../models/create_vote_request.dart';
import 'vote_remote_data_source.dart';

/// 투표 API 를 Dio 로 호출합니다.
///
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
class VoteRemoteDataSourceImpl implements VoteRemoteDataSource {
  const VoteRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<int> createVote(CreateVoteRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/schedule-votes',
      data: request.toJson(),
    );
    final scheduleId = _data(response)['scheduleId'];
    if (scheduleId is! int) throw _badResponse(response);
    return scheduleId;
  }

  /// 공통 응답 { success, data, error, timestamp } 에서 data 를 꺼냅니다.
  ///
  /// 응답 형식이 다르면 크래시 대신 DioException 을 던져 Repository 에서 처리되게 합니다.
  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) throw _badResponse(response);
    return data;
  }

  DioException _badResponse(Response<Map<String, dynamic>> response) =>
      DioException.badResponse(
        statusCode: response.statusCode ?? 200,
        requestOptions: response.requestOptions,
        response: response,
      );
}
