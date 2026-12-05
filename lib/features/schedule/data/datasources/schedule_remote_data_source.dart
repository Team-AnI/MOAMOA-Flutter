import '../models/create_schedule_request.dart';
import '../models/delete_schedule_request.dart';
import '../models/fetch_schedule_request.dart';
import '../models/fetch_schedules_request.dart';
import '../models/schedule_model.dart';
import '../models/update_schedule_request.dart';

/// 일정 API 호출 (API 명세 2장)
abstract interface class ScheduleRemoteDataSource {
  /// POST /v1/meetings/{meetingId}/schedules. 응답은 scheduleId·title·startAt 만 있습니다.
  Future<ScheduleModel> createSchedule(CreateScheduleRequest request);

  /// GET /v1/meetings/{meetingId}/schedules?from=&to=. 목록 응답에는 description 이 없습니다.
  Future<List<ScheduleModel>> fetchSchedules(FetchSchedulesRequest request);

  /// GET /v1/meetings/{meetingId}/schedules/{scheduleId}
  Future<ScheduleModel> fetchSchedule(FetchScheduleRequest request);

  /// PATCH /v1/meetings/{meetingId}/schedules/{scheduleId}
  Future<void> updateSchedule(UpdateScheduleRequest request);

  /// DELETE /v1/meetings/{meetingId}/schedules/{scheduleId}
  Future<void> deleteSchedule(DeleteScheduleRequest request);
}
