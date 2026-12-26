import 'package:freezed_annotation/freezed_annotation.dart';

part 'fetch_schedule_responses_request.freezed.dart';

/// 참석 현황 조회(2-7) 요청. 요청 본문은 없고 경로에만 씁니다.
@freezed
abstract class FetchScheduleResponsesRequest
    with _$FetchScheduleResponsesRequest {
  const factory FetchScheduleResponsesRequest({
    required int meetingId,
    required int scheduleId,
  }) = _FetchScheduleResponsesRequest;
}
