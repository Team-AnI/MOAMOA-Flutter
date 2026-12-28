import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/network/utc_iso_string.dart';

part 'create_schedule_request.freezed.dart';
part 'create_schedule_request.g.dart';

/// 일정 생성(2-1) 요청. [toJson] 은 요청 본문(title, description, startAt, endAt, location, preparation, responseDeadlineAt)이 됩니다.
/// 일시는 보낼 때 UTC ISO-8601 문자열로 바꿉니다. 선택 항목은 값이 없으면 본문에서 뺍니다.
/// [responseDeadlineAt] 을 빼면 서버는 시작 일시까지 참석 응답을 받습니다.
@freezed
abstract class CreateScheduleRequest with _$CreateScheduleRequest {
  const factory CreateScheduleRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    required String title,
    @JsonKey(includeIfNull: false) String? description,
    @JsonKey(toJson: utcIsoString) required DateTime startAt,
    @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull) DateTime? endAt,
    @JsonKey(includeIfNull: false) String? location,
    @JsonKey(includeIfNull: false) String? preparation,
    @JsonKey(includeIfNull: false, toJson: utcIsoStringOrNull)
    DateTime? responseDeadlineAt,
  }) = _CreateScheduleRequest;

  factory CreateScheduleRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateScheduleRequestFromJson(json);
}
