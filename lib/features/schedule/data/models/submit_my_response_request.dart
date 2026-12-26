import 'package:freezed_annotation/freezed_annotation.dart';

import 'schedule_response_status.dart';

part 'submit_my_response_request.freezed.dart';
part 'submit_my_response_request.g.dart';

/// 내 참석 응답(2-6) 요청. [toJson] 은 요청 본문(status)이 됩니다.
/// 이미 응답했으면 이 값으로 바꿉니다.
@freezed
abstract class SubmitMyResponseRequest with _$SubmitMyResponseRequest {
  const factory SubmitMyResponseRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int scheduleId,
    required ScheduleResponseStatus status,
  }) = _SubmitMyResponseRequest;

  factory SubmitMyResponseRequest.fromJson(Map<String, dynamic> json) =>
      _$SubmitMyResponseRequestFromJson(json);
}
