import 'package:dio/dio.dart';

import '../models/create_schedule_request.dart';
import '../models/delete_schedule_request.dart';
import '../models/fetch_schedule_request.dart';
import '../models/fetch_schedules_request.dart';
import '../models/schedule_model.dart';
import '../models/update_schedule_request.dart';
import 'schedule_remote_data_source.dart';

/// 일정 API 를 Dio 로 호출합니다.
///
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
class ScheduleRemoteDataSourceImpl implements ScheduleRemoteDataSource {
  const ScheduleRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  String _schedulesPath(int meetingId) => '/v1/meetings/$meetingId/schedules';

  @override
  Future<ScheduleModel> createSchedule(CreateScheduleRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _schedulesPath(request.meetingId),
      data: request.toJson(),
    );
    return ScheduleModel.fromJson(_data(response));
  }

  @override
  Future<List<ScheduleModel>> fetchSchedules(
    FetchSchedulesRequest request,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _schedulesPath(request.meetingId),
      queryParameters: request.toQueryParameters(),
    );
    final schedules = _data(response)['schedules'] as List<dynamic>;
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
    return ScheduleModel.fromJson(_data(response));
  }

  @override
  Future<void> updateSchedule(UpdateScheduleRequest request) async {
    await _dio.patch<Map<String, dynamic>>(
      '${_schedulesPath(request.meetingId)}/${request.scheduleId}',
      data: request.body,
    );
  }

  @override
  Future<void> deleteSchedule(DeleteScheduleRequest request) async {
    await _dio.delete<Map<String, dynamic>>(
      '${_schedulesPath(request.meetingId)}/${request.scheduleId}',
    );
  }

  /// 공통 응답 { success, data, error, timestamp } 에서 data 를 꺼냅니다.
  ///
  /// 응답 형식이 다르면 크래시 대신 DioException 을 던져 Repository 에서 처리되게 합니다.
  Map<String, dynamic> _data(Response<Map<String, dynamic>> response) {
    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 200,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return data;
  }
}
