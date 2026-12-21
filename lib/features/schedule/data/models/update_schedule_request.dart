import 'package:freezed_annotation/freezed_annotation.dart';

part 'update_schedule_request.freezed.dart';

/// 일정 수정(2-4) 요청. [UpdateScheduleRequestX.toJson] 은 요청 본문이 됩니다.
///
/// 보낸 필드만 바뀝니다. 값이 null 인 필드는 본문에서 빼서 기존 값을 그대로 둡니다.
/// 설명·종료 일시·장소는 서버에 null 을 보내야 비워지므로 `clearXxx` 로 따로 받습니다.
/// 같은 필드라도 빼거나 null 을 보내야 해서 `includeIfNull` 로는 본문을 만들 수 없어 [UpdateScheduleRequestX.toJson] 을 직접 둡니다.
@freezed
abstract class UpdateScheduleRequest with _$UpdateScheduleRequest {
  @Assert(
    '!clearDescription || description == null',
    '설명을 비울 때는 description 을 함께 넣지 않습니다.',
  )
  @Assert('!clearEndAt || endAt == null', '종료 일시를 비울 때는 endAt 을 함께 넣지 않습니다.')
  @Assert(
    '!clearLocation || location == null',
    '장소를 비울 때는 location 을 함께 넣지 않습니다.',
  )
  const factory UpdateScheduleRequest({
    required int meetingId,
    required int scheduleId,
    String? title,
    String? description,
    DateTime? startAt,
    DateTime? endAt,
    String? location,
    @Default(false) bool clearDescription,
    @Default(false) bool clearEndAt,
    @Default(false) bool clearLocation,
  }) = _UpdateScheduleRequest;
}

extension UpdateScheduleRequestX on UpdateScheduleRequest {
  /// 요청 본문. 일시는 UTC ISO-8601 문자열로 바꿉니다.
  Map<String, Object?> toJson() => {
    'title': ?title,
    if (clearDescription) 'description': null else 'description': ?description,
    'startAt': ?_utcIsoString(startAt),
    if (clearEndAt) 'endAt': null else 'endAt': ?_utcIsoString(endAt),
    if (clearLocation) 'location': null else 'location': ?location,
  };
}

String? _utcIsoString(DateTime? dateTime) =>
    dateTime?.toUtc().toIso8601String();
