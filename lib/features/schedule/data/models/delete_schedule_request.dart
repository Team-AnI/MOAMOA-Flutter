import 'package:freezed_annotation/freezed_annotation.dart';

part 'delete_schedule_request.freezed.dart';

/// 일정 삭제(2-5) 요청
@freezed
abstract class DeleteScheduleRequest with _$DeleteScheduleRequest {
  const factory DeleteScheduleRequest({
    required int meetingId,
    required int scheduleId,
  }) = _DeleteScheduleRequest;
}
