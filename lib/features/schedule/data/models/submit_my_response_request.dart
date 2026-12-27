import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_my_response_request.freezed.dart';
part 'submit_my_response_request.g.dart';

/// 내 참석 응답(2-6) 요청. [toJson] 은 요청 본문(status)이 됩니다.
/// 이미 응답했으면 이 값으로 바꿉니다.
///
/// [status] 는 서버 값 그대로 ATTENDING(참석) · NOT_ATTENDING(불참) · UNDECIDED(미정) 중 하나입니다.
/// 앱의 참석 응답 값을 서버 값으로 바꾸는 건 Repository 가 맡습니다.
@freezed
abstract class SubmitMyResponseRequest with _$SubmitMyResponseRequest {
  const factory SubmitMyResponseRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int scheduleId,
    required String status,
  }) = _SubmitMyResponseRequest;

  factory SubmitMyResponseRequest.fromJson(Map<String, dynamic> json) =>
      _$SubmitMyResponseRequestFromJson(json);
}
