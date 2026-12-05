import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_schedule_request.freezed.dart';
part 'create_schedule_request.g.dart';

/// 일정 생성(2-1) 요청. [toJson] 은 요청 본문(title, description, startAt, endAt, location)이 됩니다.
/// 일시는 ISO-8601 문자열입니다. 선택 항목은 값이 없으면 본문에서 뺍니다.
@freezed
abstract class CreateScheduleRequest with _$CreateScheduleRequest {
  const factory CreateScheduleRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    required String title,
    @JsonKey(includeIfNull: false) String? description,
    required String startAt,
    @JsonKey(includeIfNull: false) String? endAt,
    @JsonKey(includeIfNull: false) String? location,
  }) = _CreateScheduleRequest;

  factory CreateScheduleRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateScheduleRequestFromJson(json);
}
