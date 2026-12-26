import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:moamoa/core/network/utc_iso_string.dart';

part 'create_vote_request.freezed.dart';
part 'create_vote_request.g.dart';

/// 투표 만들기(5-1) 요청. [toJson] 은 요청 본문(title, voteDeadlineAt, meetingTimes)이 됩니다.
/// 일시는 보낼 때 UTC ISO-8601 문자열로 바꿉니다.
@freezed
abstract class CreateVoteRequest with _$CreateVoteRequest {
  const factory CreateVoteRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    required String title,
    @JsonKey(toJson: utcIsoString) required DateTime voteDeadlineAt,
    @JsonKey(toJson: utcIsoStrings) required List<DateTime> meetingTimes,
  }) = _CreateVoteRequest;

  factory CreateVoteRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateVoteRequestFromJson(json);
}
