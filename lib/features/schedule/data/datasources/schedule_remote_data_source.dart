import '../models/create_schedule_request.dart';
import '../models/schedule_model.dart';

/// 일정 API 호출 (API 명세 2장)
abstract interface class ScheduleRemoteDataSource {
  /// POST /v1/meetings/{meetingId}/schedules. 응답은 scheduleId·title·startAt 만 있습니다.
  Future<ScheduleModel> createSchedule(CreateScheduleRequest request);
}
