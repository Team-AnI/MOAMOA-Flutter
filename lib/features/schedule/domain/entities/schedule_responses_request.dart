import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule_responses_request.freezed.dart';

/// 일정의 참석 현황 조회 요청입니다. (API 2-7)
@freezed
abstract class ScheduleResponsesRequest with _$ScheduleResponsesRequest {
  const factory ScheduleResponsesRequest({
    required int meetingId,
    required int scheduleId,
  }) = _ScheduleResponsesRequest;
}
