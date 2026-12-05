import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_schedule_request.freezed.dart';

/// 일정 수정(2-4) 요청
///
/// [body] 는 요청 본문 그대로입니다. 보낸 필드만 바뀝니다.
/// - 키가 없음: 기존 값 유지
/// - 값이 null: 값 비우기 (description, endAt, location 만 가능)
@freezed
abstract class UpdateScheduleRequest with _$UpdateScheduleRequest {
  const factory UpdateScheduleRequest({
    required int meetingId,
    required int scheduleId,
    required Map<String, Object?> body,
  }) = _UpdateScheduleRequest;
}
