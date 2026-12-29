import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';

part 'schedule_response_submit_request.freezed.dart';

/// 내 참석 응답 요청입니다. 이미 응답했으면 [status] 로 바꿉니다. (API 2-6)
@freezed
abstract class ScheduleResponseSubmitRequest
    with _$ScheduleResponseSubmitRequest {
  const factory ScheduleResponseSubmitRequest({
    required int meetingId,
    required int scheduleId,
    required ScheduleResponseStatus status,
  }) = _ScheduleResponseSubmitRequest;
}
