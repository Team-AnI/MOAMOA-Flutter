import 'package:freezed_annotation/freezed_annotation.dart';

part 'confirm_schedule_request.freezed.dart';
part 'confirm_schedule_request.g.dart';

/// 일정 확정(5-5) 요청. [toJson] 은 요청 본문(meetingTime)이 됩니다.
/// 일시는 보낼 때 UTC ISO-8601 문자열로 바꿉니다.
@freezed
abstract class ConfirmScheduleRequest with _$ConfirmScheduleRequest {
  const factory ConfirmScheduleRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int scheduleId,
    @JsonKey(toJson: _utcIsoString) required DateTime meetingTime,
  }) = _ConfirmScheduleRequest;

  factory ConfirmScheduleRequest.fromJson(Map<String, dynamic> json) =>
      _$ConfirmScheduleRequestFromJson(json);
}

String _utcIsoString(DateTime dateTime) => dateTime.toUtc().toIso8601String();
