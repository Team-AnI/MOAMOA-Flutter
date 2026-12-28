import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule_update_request.freezed.dart';

/// 일정 수정 요청. 바뀐 필드만 값이 있고, null 인 필드는 바꾸지 않습니다. (API 2-4)
///
/// 선택 항목을 비우는 경우:
/// - [description]·[location]·[preparation]: 빈 문자열 `''` 이면 비웁니다.
/// - [endAt]: [clearEndAt] 이 true 이면 비웁니다. 이때 [endAt] 은 넣지 않습니다.
/// - [responseDeadlineAt]: [clearResponseDeadlineAt] 이 true 이면 비워 시작 일시까지 응답을 받습니다. 이때 [responseDeadlineAt] 은 넣지 않습니다.
@freezed
abstract class ScheduleUpdateRequest with _$ScheduleUpdateRequest {
  @Assert('!clearEndAt || endAt == null', '종료 일시를 비울 때는 endAt 을 함께 넣지 않습니다.')
  @Assert(
    '!clearResponseDeadlineAt || responseDeadlineAt == null',
    '참석 응답 마감을 비울 때는 responseDeadlineAt 을 함께 넣지 않습니다.',
  )
  const factory ScheduleUpdateRequest({
    required int meetingId,
    required int scheduleId,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    String? location,
    @Default(false) bool clearEndAt,
    String? preparation,
    DateTime? responseDeadlineAt,
    @Default(false) bool clearResponseDeadlineAt,
  }) = _ScheduleUpdateRequest;
}
