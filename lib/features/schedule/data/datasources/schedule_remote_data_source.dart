import '../models/create_schedule_request.dart';

/// 일정 API 호출 (API 명세 2장)
abstract interface class ScheduleRemoteDataSource {
  /// POST /v1/meetings/{meetingId}/schedules. 만든 일정의 id(scheduleId)를 돌려줍니다.
  ///
  /// 응답에는 scheduleId·title·startAt 만 있어 일정 전체(ScheduleModel)로 읽지 않습니다.
  Future<int> createSchedule(CreateScheduleRequest request);
}
