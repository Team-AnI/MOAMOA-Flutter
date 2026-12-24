import 'package:freezed_annotation/freezed_annotation.dart';

part 'fetch_schedule_request.freezed.dart';

/// 일정 상세 조회(2-3) 요청. 모두 경로 값이라 본문이 없습니다.
@freezed
abstract class FetchScheduleRequest with _$FetchScheduleRequest {
  const factory FetchScheduleRequest({
    required int meetingId,
    required int scheduleId,
  }) = _FetchScheduleRequest;
}
