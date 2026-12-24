import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_schedule_request.freezed.dart';

/// 일정 수정(2-4) 요청. [UpdateScheduleRequestX.toJson] 은 요청 본문이 됩니다.
///
/// 보낸 필드만 바뀝니다. 값이 null 인 필드는 본문에서 빼서 기존 값을 그대로 둡니다.
/// 서버는 설명·종료 일시·장소에 null 을 받아야 비우므로, 도메인 `ScheduleUpdateRequest` 와 같은 규칙으로 받아 본문에서 null 로 바꿉니다.
/// - [description]·[location]: 빈 문자열 `''` 이면 null 을 보냅니다.
/// - [endAt]: [clearEndAt] 이 true 이면 null 을 보냅니다. 이때 [endAt] 은 넣지 않습니다.
///
/// 같은 필드라도 빼거나 null 을 보내야 해서 `includeIfNull` 로는 본문을 만들 수 없어 [UpdateScheduleRequestX.toJson] 을 직접 둡니다.
@freezed
abstract class UpdateScheduleRequest with _$UpdateScheduleRequest {
  @Assert('!clearEndAt || endAt == null', '종료 일시를 비울 때는 endAt 을 함께 넣지 않습니다.')
  const factory UpdateScheduleRequest({
    required int meetingId,
    required int scheduleId,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    String? location,
    @Default(false) bool clearEndAt,
  }) = _UpdateScheduleRequest;
}

extension UpdateScheduleRequestX on UpdateScheduleRequest {
  /// 요청 본문. 일시는 UTC ISO-8601 문자열로 바꿉니다.
  Map<String, Object?> toJson() => {
    'title': ?title,
    if (description case final description?)
      'description': description.isEmpty ? null : description,
    'startAt': ?_utcIsoString(startAt),
    if (clearEndAt) 'endAt': null else 'endAt': ?_utcIsoString(endAt),
    if (location case final location?)
      'location': location.isEmpty ? null : location,
  };
}

String? _utcIsoString(DateTime? dateTime) =>
    dateTime?.toUtc().toIso8601String();
