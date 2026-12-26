import '../models/create_schedule_request.dart';
import '../models/delete_schedule_request.dart';
import '../models/fetch_schedule_request.dart';
import '../models/fetch_schedule_responses_request.dart';
import '../models/fetch_schedules_request.dart';
import '../models/schedule_model.dart';
import '../models/schedule_responses_model.dart';
import '../models/submit_my_response_request.dart';
import '../models/update_schedule_request.dart';

/// 일정 API 호출 (API 명세 2장)
abstract interface class ScheduleRemoteDataSource {
  /// POST /v1/meetings/{meetingId}/schedules. 만든 일정의 id(scheduleId)를 돌려줍니다.
  ///
  /// 응답에는 scheduleId·title·startAt 만 있어 일정 전체(ScheduleModel)로 읽지 않습니다.
  Future<int> createSchedule(CreateScheduleRequest request);

  /// GET /v1/meetings/{meetingId}/schedules?from=&to=. 기간과 겹치는 일정을 시작 일시 순으로 돌려줍니다.
  ///
  /// 목록 응답에는 description 이 없습니다.
  Future<List<ScheduleModel>> fetchSchedules(FetchSchedulesRequest request);

  /// GET /v1/meetings/{meetingId}/schedules/{scheduleId}. 설명까지 담긴 일정 한 건을 돌려줍니다.
  Future<ScheduleModel> fetchSchedule(FetchScheduleRequest request);

  /// DELETE /v1/meetings/{meetingId}/schedules/{scheduleId}. 일정의 출석·투표·참석 응답도 함께 지워집니다.
  ///
  /// 응답의 scheduleId 는 요청한 값과 같아 돌려주지 않습니다.
  Future<void> deleteSchedule(DeleteScheduleRequest request);

  /// PATCH /v1/meetings/{meetingId}/schedules/{scheduleId}. 요청에 담긴 필드만 바꿉니다.
  ///
  /// 응답으로 오는 수정된 일정은 쓰지 않아 돌려주지 않습니다.
  Future<void> updateSchedule(UpdateScheduleRequest request);

  /// GET /v1/meetings/{meetingId}/schedules/{scheduleId}/responses. 응답별 인원·구성원과 내 응답, 응답 마감을 돌려줍니다.
  ///
  /// 응답의 scheduleId 는 요청한 값과 같아 읽지 않습니다.
  Future<ScheduleResponsesModel> fetchScheduleResponses(
    FetchScheduleResponsesRequest request,
  );

  /// PUT /v1/meetings/{meetingId}/schedules/{scheduleId}/responses/me. 내 참석 여부를 저장하고, 이미 응답했으면 바꿉니다.
  ///
  /// 응답으로 오는 저장된 상태·응답 일시는 쓰지 않아 돌려주지 않습니다.
  Future<void> submitMyResponse(SubmitMyResponseRequest request);
}
