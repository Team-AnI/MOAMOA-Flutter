import 'package:dio/dio.dart';

import '../../../../core/network/api_response_x.dart';
import '../models/create_schedule_request.dart';
import '../models/delete_schedule_request.dart';
import '../models/fetch_schedule_request.dart';
import '../models/fetch_schedule_responses_request.dart';
import '../models/fetch_schedules_request.dart';
import '../models/schedule_model.dart';
import '../models/schedule_responses_model.dart';
import '../models/submit_my_response_request.dart';
import '../models/update_schedule_request.dart';
import 'schedule_remote_data_source.dart';

/// 일정 API 를 Dio 로 호출합니다.
///
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
/// 공통 응답의 data 는 core 인터셉터가 꺼내 주므로 `response.data` 를 바로 씁니다.
class ScheduleRemoteDataSourceImpl implements ScheduleRemoteDataSource {
  const ScheduleRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  String _schedulesPath(int meetingId) => '/v1/meetings/$meetingId/schedules';

  @override
  Future<int> createSchedule(CreateScheduleRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _schedulesPath(request.meetingId),
      data: request.toJson(),
    );
    final scheduleId = response.data?['scheduleId'];
    if (scheduleId is! int) throw response.badResponse();
    return scheduleId;
  }

  @override
  Future<List<ScheduleModel>> fetchSchedules(
    FetchSchedulesRequest request,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _schedulesPath(request.meetingId),
      queryParameters: request.toJson(),
    );
    final schedules = response.data?['schedules'];
    if (schedules is! List<dynamic>) throw response.badResponse();
    return [
      for (final schedule in schedules)
        ScheduleModel.fromJson(schedule as Map<String, dynamic>),
    ];
  }

  @override
  Future<ScheduleModel> fetchSchedule(FetchScheduleRequest request) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${_schedulesPath(request.meetingId)}/${request.scheduleId}',
    );
    final data = response.data;
    if (data == null) throw response.badResponse();
    return ScheduleModel.fromJson(data);
  }

  @override
  Future<void> deleteSchedule(DeleteScheduleRequest request) async {
    await _dio.delete<Map<String, dynamic>>(
      '${_schedulesPath(request.meetingId)}/${request.scheduleId}',
    );
  }

  @override
  Future<void> updateSchedule(UpdateScheduleRequest request) async {
    await _dio.patch<Map<String, dynamic>>(
      '${_schedulesPath(request.meetingId)}/${request.scheduleId}',
      data: request.toJson(),
    );
  }

  @override
  Future<ScheduleResponsesModel> fetchScheduleResponses(
    FetchScheduleResponsesRequest request,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${_schedulesPath(request.meetingId)}/${request.scheduleId}/responses',
    );
    final data = response.data;
    if (data == null) throw response.badResponse();
    return ScheduleResponsesModel.fromJson(data);
  }

  @override
  Future<void> submitMyResponse(SubmitMyResponseRequest request) async {
    await _dio.put<Map<String, dynamic>>(
      '${_schedulesPath(request.meetingId)}/${request.scheduleId}/responses/me',
      data: request.toJson(),
    );
  }
}
